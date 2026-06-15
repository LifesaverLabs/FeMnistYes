// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

class ModeStats {
  const ModeStats({
    required this.maxScore,
    required this.bigScore,
    required this.initialScore,
    required this.lowScore,
  });
  final int maxScore;
  final int bigScore;
  final int initialScore;
  final int lowScore;
}

const Map<String, ModeStats> modeStatsMap = {
  'Fast Bystander': ModeStats(
    maxScore: 100,
    bigScore: 95,
    initialScore: 95,
    lowScore: 30,
  ),
  'Complete Consent': ModeStats(
    maxScore: 105,
    bigScore: 97,
    initialScore: 96,
    lowScore: 50,
  ),
  'Healthy Consent': ModeStats(
    maxScore: 110,
    bigScore: 100,
    initialScore: 97,
    lowScore: 55,
  ),
};

int maxScorePerMode(final String currentMode) =>
    modeStatsMap[currentMode]?.maxScore ?? 100;

int bigScorePerMode(final String currentMode) =>
    modeStatsMap[currentMode]?.bigScore ?? 95;

int lowScorePerMode(final String currentMode) =>
    modeStatsMap[currentMode]?.lowScore ?? 50;
