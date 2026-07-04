// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/demo/demo_partner.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';
import 'package:saferyes/features/journal/models/journal_note.dart';
import 'package:saferyes/features/journal/models/score_trend.dart';

part 'journal_state.dart';

/// Journal lock, entries, partner-scoped bulk delete, private notes and the
/// score trend (specs 07 §§1.1/4.3/4.13, 03 §§4–11, 01 §6).
///
/// The prototype has no auto-relock, but the design README/ARCHITECTURE call
/// for the journal to re-lock after 2 minutes away — implemented via
/// [onAppBackgrounded]/[onAppResumed] with an injectable [autoRelockAfter].
///
/// When a [SettingsStore] is supplied, the durable [JournalState.practice] flag
/// is hydrated on construction and persisted on change; all other fields (lock,
/// notes, manage/toast state) are transient and never stored. With no store the
/// cubit runs purely in-memory.
class JournalCubit extends Cubit<JournalState> {
  JournalCubit({
    required final Clock clock,
    this.autoRelockAfter = const Duration(minutes: 2),
    final List<JournalEntry>? entries,
    final Map<String, JournalNote>? notes,
    final SettingsStore? store,
  }) : _clock = clock,
       _store = store,
       super(
         JournalState(
           entries: entries ?? defaultJournalEntries,
           notes: notes ?? defaultNoteSeed(),
         ),
       ) {
    if (store != null) {
      _hydrate(store);
    }
  }

  final Clock _clock;

  final SettingsStore? _store;

  static const String _keyPractice = 'journal.practice';

  Future<void> _hydrate(final SettingsStore store) async {
    final bool practice = await store.getBool(
      _keyPractice,
      fallback: state.practice,
    );
    if (isClosed) {
      return;
    }
    emit(state.copyWith(practice: practice));
  }

  /// How long the app may stay backgrounded before the journal re-locks.
  final Duration autoRelockAfter;

  DateTime? _backgroundedAt;

  // ── Lock (spec 07 §4.3) ────────────────────────────────────────────────

  /// `unlockJournal` → `{unlocked: true}` (after the biometric prompt).
  void unlockJournal() => emit(state.copyWith(unlocked: true));

  /// Manual re-lock (not in the prototype; required by the architecture).
  void relock() => emit(state.copyWith(unlocked: false));

  /// Call when the app moves to the background; starts the away timer.
  void onAppBackgrounded() {
    if (state.unlocked) {
      _backgroundedAt = _clock.now();
    }
  }

  /// Call when the app returns to the foreground; re-locks the journal when
  /// the app was away for [autoRelockAfter] or longer.
  void onAppResumed() {
    final away = _backgroundedAt;
    _backgroundedAt = null;
    if (away == null || !state.unlocked) {
      return;
    }
    if (_clock.now().difference(away) >= autoRelockAfter) {
      relock();
    }
  }

  // ── Practice toggle (spec 07 §4.3) ─────────────────────────────────────

  /// `togglePractice` flips `practice`.
  void togglePractice() {
    emit(state.copyWith(practice: !state.practice));
    _store?.setBool(_keyPractice, value: state.practice);
  }

  // ── Manage entries / partner-scoped delete (spec 07 §4.13, 03 §10) ─────

  /// Entering the manage screen resets the toast, confirmation and
  /// acknowledgement.
  void openManage() => emit(
    state.copyWith(toast: '', confirmPartner: '', deleteAcknowledged: false),
  );

  /// Leaving resets the same fields.
  void closeManage() => emit(
    state.copyWith(toast: '', confirmPartner: '', deleteAcknowledged: false),
  );

  /// A partner row's delete button opens the confirm sheet with the
  /// acknowledgement reset.
  void requestDelete(final String name) => emit(
    state.copyWith(confirmPartner: name, deleteAcknowledged: false),
  );

  /// Closes the confirm sheet and resets the acknowledgement.
  void cancelDelete() =>
      emit(state.copyWith(confirmPartner: '', deleteAcknowledged: false));

  /// Flips the acknowledgement checkbox.
  void toggleDeleteAcknowledged() =>
      emit(state.copyWith(deleteAcknowledged: !state.deleteAcknowledged));

  /// Guarded by the acknowledgement; appends the partner to
  /// [JournalState.deletedPartners] and shows the toast. (Reached only through
  /// the biometric gate in the real app — spec 07 §4.24.)
  void doDelete() {
    if (!state.deleteAcknowledged || state.confirmPartner.isEmpty) {
      return;
    }
    final name = state.confirmPartner;
    emit(
      state.copyWith(
        deletedPartners: [...state.deletedPartners, name],
        confirmPartner: '',
        deleteAcknowledged: false,
        toast: journalManageToastFor(name),
      ),
    );
  }

  // ── Private notes (spec 03 §5.1, verbatim semantics) ───────────────────

  /// Opens the composer for [kind] (`'yellow'`/`'clear'`) with the current
  /// text (or `''`) as the draft.
  void openNote(final String kind) => emit(
    state.copyWith(noteKind: kind, noteDraft: state.notes[kind]?.text ?? ''),
  );

  /// Updates the draft.
  void changeNoteDraft(final String text) =>
      emit(state.copyWith(noteDraft: text));

  /// Closes the composer, clearing the draft.
  void closeNote() => emit(state.copyWith(noteKind: '', noteDraft: null));

  /// Guarded non-empty trim. New note → fresh record; changed
  /// text → previous text (if any) is pushed onto the revisions as
  /// `{text, at: prev.updatedAt}`; unchanged → no-op. Always closes.
  void saveNote() {
    final kind = state.noteKind;
    final text = (state.noteDraft ?? '').trim();
    if (kind.isEmpty || text.isEmpty) {
      return;
    }
    final now = _clock.now();
    final notes = Map<String, JournalNote>.of(state.notes);
    final prev = notes[kind];
    if (prev == null) {
      notes[kind] = JournalNote(text: text, createdAt: now, updatedAt: now);
    } else if (prev.text != text) {
      notes[kind] = JournalNote(
        text: text,
        createdAt: prev.createdAt,
        updatedAt: now,
        revisions: [
          ...prev.revisions,
          if (prev.text.isNotEmpty)
            NoteRevision(text: prev.text, at: prev.updatedAt),
        ],
      );
    }
    emit(state.copyWith(notes: notes, noteKind: '', noteDraft: null));
  }

  /// Keeps the record: the current text is pushed to the
  /// revisions and the note becomes `{text: '', deleted: true}`. Revisions
  /// survive until the whole entry is deleted.
  void deleteNote() {
    final kind = state.noteKind;
    final notes = Map<String, JournalNote>.of(state.notes);
    final prev = notes[kind];
    if (prev != null) {
      notes[kind] = JournalNote(
        text: '',
        createdAt: prev.createdAt,
        updatedAt: _clock.now(),
        revisions: [
          ...prev.revisions,
          if (prev.text.isNotEmpty)
            NoteRevision(text: prev.text, at: prev.updatedAt),
        ],
        deleted: true,
      );
    }
    emit(state.copyWith(notes: notes, noteKind: '', noteDraft: null));
  }
}
