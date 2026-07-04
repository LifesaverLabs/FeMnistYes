// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:intl/intl.dart';

import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent.dart';
import 'package:saferyes/features/sti/health/health_document_import_service.dart';
import 'package:saferyes/features/sti/health/health_records_service.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

/// Testable seam for the simulated document-parse timer.
typedef StiTimerStart =
    Timer Function(Duration duration, void Function() callback);

/// Cubit for the STI conversation flow (spec 07 §4.6, spec 05 §4/§9/§10).
///
/// When a [SettingsStore] is supplied, the durable saved outcome of the
/// conversation — whether the topic is sealed ([StiState.done]) plus the
/// user's saved "mine" answers ([StiState.lastTested], [StiState.celibacy])
/// and the chosen sharing level ([StiState.shareLevel]) — is hydrated on
/// construction and persisted on change. Transient step/verify-flow fields
/// (step, sub-flow stages, upload/parse timers) are never stored. With no
/// store the cubit runs purely in-memory.
class StiCubit extends Cubit<StiState> {
  StiCubit({
    this.healthAppName = stiHealthAppIos,
    final StiTimerStart? startTimer,
    final HealthRecordsService? health,
    final HealthDocumentImportService? documentImport,
    final ConsumerHealthConsentRepository? healthConsent,
    final AuditLedger? ledger,
    final SettingsStore? store,
  }) : _startTimer = startTimer ?? Timer.new,
       _health = health ?? const UnavailableHealthRecordsService(),
       _documentImport = documentImport,
       _healthConsent = healthConsent,
       _ledger = ledger,
       _store = store,
       super(const StiState()) {
    if (store != null) {
      _hydrate(store);
    }
  }

  /// Platform health source: [stiHealthAppAndroid] or [stiHealthAppIos].
  final String healthAppName;

  final StiTimerStart _startTimer;
  final HealthRecordsService _health;
  final HealthDocumentImportService? _documentImport;
  final ConsumerHealthConsentRepository? _healthConsent;
  final AuditLedger? _ledger;
  Timer? _parseTimer;

  final SettingsStore? _store;

  static const String _keyDone = 'sti.done';
  static const String _keyLastTested = 'sti.lastTested';
  static const String _keyCelibacy = 'sti.celibacy';
  static const String _keyShareLevel = 'sti.shareLevel';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool done = await store.getBool(_keyDone, fallback: state.done);
    final String? lastTested = await store.getString(_keyLastTested);
    final String? celibacy = await store.getString(_keyCelibacy);
    final String? shareLevel = await store.getString(_keyShareLevel);
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        done: done,
        lastTested: _byName(LastTested.values, lastTested, state.lastTested),
        celibacy: _byName(Celibacy.values, celibacy, state.celibacy),
        shareLevel: _byName(ShareLevel.values, shareLevel, state.shareLevel),
      ),
    );
  }

  /// Resolves an enum by its `.name`, falling back when unset/unknown.
  static T _byName<T extends Enum>(
    final List<T> values,
    final String? name,
    final T fallback,
  ) {
    if (name == null) {
      return fallback;
    }
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }
    return fallback;
  }

  @override
  Future<void> close() {
    _parseTimer?.cancel();
    return super.close();
  }

  // ── Navigation (spec 05 §9, verbatim handlers) ─────────────────────────

  void open() => emit(state.copyWith(step: StiStep.intro));

  /// Leaves all answers in place; the topic stays incomplete.
  void dismiss() => emit(state.copyWith(step: StiStep.none));

  void toMine() => emit(state.copyWith(step: StiStep.mine));

  void toShare() => emit(state.copyWith(step: StiStep.share));

  void toTalk() => emit(state.copyWith(step: StiStep.talk));

  void toSatisfy() => emit(state.copyWith(step: StiStep.satisfy));

  void toFinish() => emit(state.copyWith(step: StiStep.finish));

  /// Seals the topic.
  void complete() {
    emit(state.copyWith(step: StiStep.none, done: true));
    _store?.setBool(_keyDone, value: state.done);
  }

  // ── Mine step ──────────────────────────────────────────────────────────

  void lastTestedTap(final LastTested value) {
    emit(state.copyWith(lastTested: value));
    _store?.setString(_keyLastTested, state.lastTested.name);
  }

  void celibacyTap(final Celibacy value) {
    emit(state.copyWith(celibacy: value));
    _store?.setString(_keyCelibacy, state.celibacy.name);
  }

  /// Guarded on both questions being answered.
  void mineNext() {
    if (!state.mineReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.share));
  }

  // ── Share step ─────────────────────────────────────────────────────────

  void shareLevelTap(final ShareLevel value) {
    emit(state.copyWith(shareLevel: value));
    _store?.setString(_keyShareLevel, state.shareLevel.name);
  }

  /// Guarded on a level being chosen.
  void shareNext() {
    if (!state.shareReady) {
      return;
    }
    emit(state.copyWith(step: StiStep.talk));
  }

  // ── Mutual-satisfaction gate ───────────────────────────────────────────

  void satYouTap(final SatAnswer value) => emit(state.copyWith(satYou: value));

  void satPartnerTap(final SatAnswer value) =>
      emit(state.copyWith(satPartner: value));

  /// Only surfaced when both say yes.
  void satSeal() {
    if (!state.satBothYes) {
      return;
    }
    emit(state.copyWith(step: StiStep.finish));
  }

  // ── Verify sub-flow (spec 07 §4.6) ─────────────────────────────────────

  /// Jumps straight to the summary if anything is imported.
  void openVerify() => emit(
    state.copyWith(
      step: StiStep.verify,
      homeVerifyStage: state.panels.isNotEmpty
          ? HomeVerifyStage.panel
          : HomeVerifyStage.idle,
    ),
  );

  /// Reads the user's real STD test results from the platform health records
  /// (Apple Health clinical records / Health Connect) and fills the verified
  /// panels from them — HIV, chlamydia, gonorrhea, syphilis, Hep B/C, HSV,
  /// trichomoniasis, whatever is on file. When no records platform is available
  /// (demo / tests / unsupported) it falls back to the illustrative
  /// [healthImport]; when a platform IS available but access is denied or
  /// nothing is on file, it stays on the connect step rather than showing
  /// anything fabricated.
  Future<void> connectHealthRecords() async {
    // MHMDA: reading health records is "collecting consumer health data", which
    // requires a separate, explicit, opt-in consent — never bundled into the
    // Terms. Gate on it before touching any records (see COMPLIANCE.md).
    final ConsumerHealthConsentRepository? consent = _healthConsent;
    if (consent != null && !(await consent.collectConsent()).isCurrent) {
      if (!isClosed) {
        emit(
          state.copyWith(
            homeVerifyStage: HomeVerifyStage.connect,
            needsHealthConsent: true,
          ),
        );
      }
      return;
    }
    if (!await _health.isAvailable()) {
      if (!isClosed) {
        healthImport();
      }
      return;
    }
    final bool granted = await _health.requestAuthorization();
    final List<StiTestResult> results = granted
        ? await _health.readStiResults()
        : const <StiTestResult>[];
    if (isClosed) {
      return;
    }
    if (results.isEmpty) {
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.connect));
      return;
    }
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final StiTestResult r in results) {
      next[r.panel] = r.toPanelEntry(
        (final DateTime d) => DateFormat.yMMM().format(d),
      );
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
    // Audit trail: record THAT health data was read (count only — no results).
    unawaited(
      _ledger?.record(AuditEventType.healthDataRead, <String, Object?>{
        'panels': results.length,
        'source': 'records',
      }),
    );
  }

  /// Records the separate, explicit MHMDA consent to COLLECT consumer health
  /// data, then proceeds to read the records. The UI must present this as its
  /// own affirmative opt-in step (copy owned by legal — see COMPLIANCE.md).
  Future<void> grantHealthCollectConsent() async {
    await _healthConsent?.grantCollect();
    unawaited(
      _ledger?.record(
        AuditEventType.healthDataConsentGranted,
        <String, Object?>{
          'scope': 'collect',
          'version': kConsumerHealthConsentVersion,
        },
      ),
    );
    if (!isClosed) {
      emit(state.copyWith(needsHealthConsent: false));
    }
    await connectHealthRecords();
  }

  /// Withdraws the collect consent (MHMDA/CPRA right) AND deletes the health
  /// data that was imported from records — leaving any user-entered results.
  Future<void> withdrawHealthConsent() async {
    await _healthConsent?.withdrawCollect();
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    final int before = next.length;
    next.removeWhere(
      (final _, final PanelEntry e) => e.kind == PanelSourceKind.records,
    );
    final int removed = before - next.length;
    unawaited(
      _ledger?.record(
        AuditEventType.healthDataConsentWithdrawn,
        <String, Object?>{'scope': 'collect'},
      ),
    );
    if (removed > 0) {
      unawaited(
        _ledger?.record(AuditEventType.healthDataDeleted, <String, Object?>{
          'panels': removed,
          'source': 'records',
        }),
      );
    }
    if (!isClosed) {
      emit(state.copyWith(panels: next, needsHealthConsent: false));
    }
  }

  /// Imports hiv/ct/gc/syph as illustrative verified records (demo fallback,
  /// merged over existing entries).
  void healthImport() {
    final entry = PanelEntry(
      source: healthAppName,
      date: stiResultDate,
      kind: PanelSourceKind.records,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final panel in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
    ]) {
      next[panel] = entry;
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
  }

  void uploadOpen() =>
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.upload));

  void connectOpen() =>
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.connect));

  /// Back to the mine step.
  void backToMine() => emit(state.copyWith(step: StiStep.mine));

  /// Starts the simulated 1600 ms parse.
  Future<void> chooseUpload(final UploadSource source) async {
    // MHMDA: uploading a lab report is also "collecting consumer health data" —
    // gate on the same collect consent.
    final ConsumerHealthConsentRepository? consent = _healthConsent;
    if (consent != null && !(await consent.collectConsent()).isCurrent) {
      if (!isClosed) {
        emit(
          state.copyWith(
            homeVerifyStage: HomeVerifyStage.connect,
            needsHealthConsent: true,
          ),
        );
      }
      return;
    }
    final String name = switch (source) {
      UploadSource.files => stiUploadFileFiles,
      UploadSource.photos => stiUploadFilePhotos,
      UploadSource.portal => stiUploadFilePortal,
    };
    final HealthDocumentImportService? importer = _documentImport;
    if (importer == null) {
      // Demo / tests: the illustrative timed parse (unchanged behavior).
      _parseTimer?.cancel();
      emit(
        state.copyWith(
          homeVerifyStage: HomeVerifyStage.parsing,
          uploadedReportFile: name,
        ),
      );
      _parseTimer = _startTimer(stiParseDelay, _finishParse);
      return;
    }
    // Device: pick a real document (FHIR export or a photo) and parse it.
    emit(
      state.copyWith(
        homeVerifyStage: HomeVerifyStage.parsing,
        uploadedReportFile: name,
      ),
    );
    final List<StiTestResult> results = await importer.pickAndImport(source);
    if (isClosed) {
      return;
    }
    if (results.isEmpty) {
      emit(state.copyWith(homeVerifyStage: HomeVerifyStage.idle));
      return;
    }
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final StiTestResult r in results) {
      next[r.panel] = r.toPanelEntry(
        (final DateTime d) => DateFormat.yMMM().format(d),
        kind: PanelSourceKind.document,
      );
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
    unawaited(
      _ledger?.record(AuditEventType.healthDataRead, <String, Object?>{
        'panels': results.length,
        'source': 'document',
      }),
    );
  }

  /// After 1600 ms (only if still parsing) merges the document into every
  /// EMPTY slot of hiv/ct/gc/syph/hepb/hepc/trich — never hsv: a standard
  /// panel doesn't cover herpes.
  void _finishParse() {
    if (state.homeVerifyStage != HomeVerifyStage.parsing) {
      return;
    }
    final entry = PanelEntry(
      source: state.uploadedReportFile,
      date: stiResultDate,
      kind: PanelSourceKind.document,
    );
    final next = Map<StiPanel, PanelEntry>.of(state.panels);
    for (final panel in const [
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
      StiPanel.hepb,
      StiPanel.hepc,
      StiPanel.trich,
    ]) {
      next.putIfAbsent(panel, () => entry);
    }
    emit(state.copyWith(panels: next, homeVerifyStage: HomeVerifyStage.panel));
  }

  // ── Testing appointment (spec 05 §4.3) ─────────────────────────────────

  void appointmentStartEdit() => emit(state.copyWith(appointmentEdit: true));

  void appointmentCancelEdit() => emit(state.copyWith(appointmentEdit: false));

  /// Requires both fields; formats the date as e.g. "Mon, Jul 8".
  void appointmentSave({required final String place, final DateTime? date}) {
    if (place.trim().isEmpty || date == null) {
      return;
    }
    emit(
      state.copyWith(
        appointmentEdit: false,
        appointment: Appointment(
          booked: true,
          place: place,
          date: formatAppointmentDate(date),
          told: false,
        ),
      ),
    );
  }

  void appointmentTellPartner() {
    final appointment = state.appointment;
    if (appointment == null) {
      return;
    }
    // `told` flips the couple-sync snapshot on, so the appointment is broadcast
    // (BLE + cloud relay) to the partner — that IS the notification.
    emit(state.copyWith(appointment: appointment.copyWith(told: true)));
  }

  /// Applies the partner's booked appointment received over couple-sync (they
  /// tapped "tell partner"). You each track your own test; this records theirs.
  void applyRemotePartnerAppointment(final Appointment appointment) =>
      emit(state.copyWith(partnerAppointment: appointment));

  void appointmentClearBook() =>
      emit(state.copyWith(appointment: null, appointmentEdit: false));

  /// Renders `Day, Mon D` (e.g. "Mon, Jul 8").
  static String formatAppointmentDate(final DateTime date) =>
      DateFormat('EEE, MMM d').format(date);
}
