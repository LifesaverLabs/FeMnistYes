// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/core/util/clock.dart';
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
class JournalCubit extends Cubit<JournalState> {
  JournalCubit({
    required final Clock clock,
    this.autoRelockAfter = const Duration(minutes: 2),
    final List<JournalEntry>? entries,
    final Map<String, JournalNote>? notes,
  }) : _clock = clock,
       super(
         JournalState(
           entries: entries ?? defaultJournalEntries,
           notes: notes ?? defaultNoteSeed(),
         ),
       );

  final Clock _clock;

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
  void togglePractice() => emit(state.copyWith(practice: !state.practice));

  // ── Manage entries / partner-scoped delete (spec 07 §4.13, 03 §10) ─────

  /// `jmOpen` — entering the manage screen resets toast/confirm/ack.
  void openManage() =>
      emit(state.copyWith(toast: '', confirmPartner: '', ack: false));

  /// `jmClose` — leaving resets the same fields.
  void closeManage() =>
      emit(state.copyWith(toast: '', confirmPartner: '', ack: false));

  /// A partner row's delete button → `{jmConfirm: name, jmAck: false}`.
  void requestDelete(final String name) =>
      emit(state.copyWith(confirmPartner: name, ack: false));

  /// `jmConfirmClose` → `{jmConfirm: '', jmAck: false}`.
  void cancelDelete() => emit(state.copyWith(confirmPartner: '', ack: false));

  /// `jmAckToggle` flips the acknowledgement checkbox.
  void toggleAck() => emit(state.copyWith(ack: !state.ack));

  /// `jmDoDelete` — guarded by the ack; appends the partner to
  /// `jDelPartners` and shows the toast. (Reached only through the
  /// biometric gate `bioJDelAll` in the real app — spec 07 §4.24.)
  void doDelete() {
    if (!state.ack || state.confirmPartner.isEmpty) {
      return;
    }
    final name = state.confirmPartner;
    emit(
      state.copyWith(
        deletedPartners: [...state.deletedPartners, name],
        confirmPartner: '',
        ack: false,
        toast: jmToastFor(name),
      ),
    );
  }

  // ── Private notes (spec 03 §5.1, verbatim semantics) ───────────────────

  /// `jnOpen` — opens the composer for [kind] (`'yellow'`/`'clear'`) with
  /// the current text (or `''`) as the draft.
  void openNote(final String kind) => emit(
    state.copyWith(noteKind: kind, noteDraft: state.notes[kind]?.text ?? ''),
  );

  /// `jnChange` — updates the draft.
  void changeNoteDraft(final String text) =>
      emit(state.copyWith(noteDraft: text));

  /// `jnClose` → `{jnOn: false, jnDraft: null}`.
  void closeNote() => emit(state.copyWith(noteKind: '', noteDraft: null));

  /// `jnSave` — guarded non-empty trim. New note → fresh record; changed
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

  /// `jnDelete` — keeps the record: the current text is pushed to the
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
