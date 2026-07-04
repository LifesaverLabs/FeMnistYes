// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/recordings/capture/session_recording_binder.dart';
import 'package:saferyes/features/recordings/capture/session_recording_service.dart';
import 'package:saferyes/features/recordings/models/sealed_recording.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';

class _FakeSink implements SessionRecordingSink {
  int starts = 0;
  int ends = 0;
  final List<(RecordingTrigger, String)> safewords = [];

  @override
  Future<bool> onSessionStart() async {
    starts++;
    return true;
  }

  @override
  Future<SealedRecording?> onSafeword(
    final RecordingTrigger trigger, {
    required final String sessionId,
  }) async {
    safewords.add((trigger, sessionId));
    return null;
  }

  @override
  Future<void> onSessionEnd() async => ends++;
}

Future<void> pump([final int turns = 4]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'binds session lifecycle + safewords (local and partner) to the sink',
    () async {
      final session = SessionCubit(
        clock: FixedClock(DateTime(2026, 7, 3)),
        tickerEnabled: false,
        listening: SimulatedListeningService(),
      );
      final sink = _FakeSink();
      var counter = 0;
      final binder = SessionRecordingBinder(
        session: session,
        sink: sink,
        newSessionId: () => 'sess${counter++}',
      );
      addTearDown(() async {
        await binder.dispose();
        await session.close();
      });

      // Session starts → buffering starts.
      session.startQuick();
      await pump();
      expect(sink.starts, 1);
      expect(sink.safewords, isEmpty);

      // A local yellow safeword seals.
      session.speakYellow(Speaker.you);
      await pump();
      expect(sink.safewords, hasLength(1));
      expect(sink.safewords.single.$1, RecordingTrigger.yellow);
      expect(sink.safewords.single.$2, 'sess0');

      // A green never seals.
      session.speakGo(Speaker.you);
      await pump();
      expect(sink.safewords, hasLength(1));

      // A PARTNER's safeword (synced in) also seals on this phone.
      session.applyRemoteSafeword(SafewordKind.red);
      await pump();
      expect(sink.safewords, hasLength(2));
      expect(sink.safewords.last.$1, RecordingTrigger.red);
      expect(sink.safewords.last.$2, 'sess0');

      // Session ends → buffer discarded.
      session.endSession();
      await pump();
      expect(sink.ends, 1);
    },
  );
}
