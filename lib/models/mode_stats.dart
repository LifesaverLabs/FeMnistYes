// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

class ModeStats {
  final int maxScore;
  final int bigScore;
  final int initialScore;
  final int lowScore;
  const ModeStats({
    required this.maxScore,
    required this.bigScore,
    required this.initialScore,
    required this.lowScore,
  });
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

int maxScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.maxScore ?? 100;
}

int bigScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.bigScore ?? 95;
}

int lowScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.lowScore ?? 50;
}
