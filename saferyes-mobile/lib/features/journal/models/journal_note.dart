// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// One earlier saved version of a private note (spec 03 §5.1).
class NoteRevision extends Equatable {
  const NoteRevision({required this.text, required this.at});

  factory NoteRevision.fromJson(final Map<String, Object?> json) =>
      NoteRevision(
        text: json['text']! as String,
        at: DateTime.parse(json['at']! as String),
      );

  final String text;
  final DateTime at;

  Map<String, Object?> toJson() => {'text': text, 'at': at.toIso8601String()};

  @override
  List<Object?> get props => [text, at];
}

/// A private per-entry note — never shared, tamper-evident revision history
/// (spec 03 §5.1 / spec 07 §4.13).
class JournalNote extends Equatable {
  const JournalNote({
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.revisions = const [],
    this.deleted = false,
  });

  factory JournalNote.fromJson(final Map<String, Object?> json) => JournalNote(
    text: json['text']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    updatedAt: DateTime.parse(json['updatedAt']! as String),
    revisions: [
      for (final r in (json['revisions'] ?? const <Object?>[]) as List<Object?>)
        NoteRevision.fromJson(r! as Map<String, Object?>),
    ],
    deleted: (json['deleted'] ?? false) as bool,
  );

  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<NoteRevision> revisions;
  final bool deleted;

  Map<String, Object?> toJson() => {
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'revisions': [for (final r in revisions) r.toJson()],
    'deleted': deleted,
  };

  @override
  List<Object?> get props => [text, createdAt, updatedAt, revisions, deleted];
}

/// `fmtTs` — `'Jun 22, 11:41 PM'` (spec 03 §5.1, verbatim behavior).
///
/// Local stand-in for the shared `core/util` formatter which does not exist
/// yet at time of writing.
String fmtTs(final DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final h12 = d.hour % 12;
  final h = h12 == 0 ? 12 : h12;
  final m = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${months[d.month - 1]} ${d.day}, $h:$m $ap';
}

/// The seeded note on the *yellow* entry (spec 03 §5.1 `noteSeed`, verbatim).
Map<String, JournalNote> defaultNoteSeed() => {
  'yellow': JournalNote(
    text:
        'Talked it all the way through the next morning. They heard me, '
        'owned it, and we agreed on a signal for next time. I feel '
        'respected — and safer with them, not less.',
    createdAt: DateTime(2026, 6, 22, 23, 41),
    updatedAt: DateTime(2026, 6, 24, 8, 6),
    revisions: [
      NoteRevision(
        text:
            'Still shaken. I said yellow around 11 and it took a beat for '
            'things to actually stop. Need to talk to them tomorrow.',
        at: DateTime(2026, 6, 22, 23, 41),
      ),
      NoteRevision(
        text:
            'Talked a little. Better, but I’m still turning it over. Want '
            'to be clear with them about the pause.',
        at: DateTime(2026, 6, 23, 9, 15),
      ),
    ],
  ),
};
