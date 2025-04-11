class ModeStats {
  final int maxScore;
  final int bigScore;
  final int lowScore;
  const ModeStats({required this.maxScore, required this.bigScore, required this.lowScore});
}

const Map<String, ModeStats> modeStatsMap = {
  'Blitz Rush': ModeStats(maxScore: 95, bigScore: 92, lowScore: 30),
  'Quick Consent': ModeStats(maxScore: 97, bigScore: 95, lowScore: 50),
  'Healthy Consent': ModeStats(maxScore: 110, bigScore: 100, lowScore: 55),
};

int maxScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.maxScore ?? 95;
}

int bigScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.bigScore ?? 92;
}

int lowScorePerMode(String currentMode) {
  return modeStatsMap[currentMode]?.lowScore ?? 92;
}
