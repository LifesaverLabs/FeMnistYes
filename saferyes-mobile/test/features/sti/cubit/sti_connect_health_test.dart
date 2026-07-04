// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/health_records_service.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

class _FakeHealth implements HealthRecordsService {
  _FakeHealth({
    this.available = false,
    this.granted = false,
    this.results = const <StiTestResult>[],
  });

  final bool available;
  final bool granted;
  final List<StiTestResult> results;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> requestAuthorization() async => granted;

  @override
  Future<List<StiTestResult>> readStiResults() async => results;
}

void main() {
  test('fills panels from real health records', () async {
    final StiCubit cubit = StiCubit(
      health: _FakeHealth(
        available: true,
        granted: true,
        results: <StiTestResult>[
          StiTestResult(
            panel: StiPanel.hiv,
            effectiveDate: DateTime.utc(2026, 3),
            interpretation: StiResultInterpretation.negative,
            loincCode: '56888-1',
            source: 'Quest Diagnostics',
          ),
          StiTestResult(
            panel: StiPanel.syph,
            effectiveDate: DateTime.utc(2026, 3),
            interpretation: StiResultInterpretation.negative,
            loincCode: '20507-0',
            source: 'Quest Diagnostics',
          ),
        ],
      ),
    );
    cubit.openVerify();
    await cubit.connectHealthRecords();

    expect(cubit.state.homeVerifyStage, HomeVerifyStage.panel);
    expect(cubit.state.panels[StiPanel.hiv]?.source, 'Quest Diagnostics');
    expect(cubit.state.panels[StiPanel.hiv]?.kind, PanelSourceKind.records);
    expect(cubit.state.panels[StiPanel.syph], isNotNull);
    expect(cubit.state.panels[StiPanel.gc], isNull); // only what's on file
    await cubit.close();
  });

  test(
    'no records platform → falls back to the illustrative demo panels',
    () async {
      final StiCubit cubit = StiCubit(health: _FakeHealth());
      await cubit.connectHealthRecords();
      // healthImport() fills the four illustrative panels.
      expect(cubit.state.panels[StiPanel.hiv], isNotNull);
      expect(cubit.state.homeVerifyStage, HomeVerifyStage.panel);
      await cubit.close();
    },
  );

  test(
    'available but access denied → stays on connect, nothing fabricated',
    () async {
      final StiCubit cubit = StiCubit(health: _FakeHealth(available: true));
      cubit.connectOpen();
      await cubit.connectHealthRecords();
      expect(cubit.state.panels, isEmpty);
      expect(cubit.state.homeVerifyStage, HomeVerifyStage.connect);
      await cubit.close();
    },
  );

  test('default StiCubit uses the unavailable stub (demo fallback)', () async {
    final StiCubit cubit = StiCubit();
    await cubit.connectHealthRecords();
    expect(cubit.state.panels[StiPanel.hiv], isNotNull);
    await cubit.close();
  });
}
