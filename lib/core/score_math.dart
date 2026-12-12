import 'dart:math' as math;

const Map<String, double> safeRouteWeights = {
  'safety': .35,
  'resilience': .25,
  'social': .15,
  'communication': .15,
  'emotional': .1,
};

Map<String, int> calculateDimensionScores({
  required Map<String, int> dimensionEarned,
  required Map<String, int> dimensionPossible,
}) {
  return {
    for (final entry in dimensionPossible.entries)
      entry.key: entry.value == 0
          ? 0
          : (((dimensionEarned[entry.key] ?? 0) / entry.value) * 100)
                .round()
                .clamp(0, 100)
                .toInt(),
  };
}

int calculateWeightedScore({
  required Map<String, int> dimensionEarned,
  required Map<String, int> dimensionPossible,
  required Map<String, double> weights,
  int earnedPoints = 0,
  int possiblePoints = 0,
}) {
  final dimensionScores = calculateDimensionScores(
    dimensionEarned: dimensionEarned,
    dimensionPossible: dimensionPossible,
  );

  var weighted = 0.0;
  var usedWeight = 0.0;
  for (final entry in weights.entries) {
    final dimensionScore = dimensionScores[entry.key];
    if (dimensionScore != null) {
      weighted += dimensionScore * entry.value;
      usedWeight += entry.value;
    }
  }

  if (usedWeight == 0) {
    if (possiblePoints == 0) return 100;
    return ((earnedPoints / possiblePoints) * 100)
        .round()
        .clamp(0, 100)
        .toInt();
  }
  return (weighted / usedWeight).round().clamp(0, 100).toInt();
}

int calculateScenarioScore({
  required Map<String, int> dimensionEarned,
  required Map<String, int> dimensionPossible,
  required Map<String, double> weights,
  int earnedPoints = 0,
  int possiblePoints = 0,
}) {
  return calculateWeightedScore(
    dimensionEarned: dimensionEarned,
    dimensionPossible: dimensionPossible,
    weights: weights,
    earnedPoints: earnedPoints,
    possiblePoints: possiblePoints,
  );
}

int baseCoinsForScore(int score) {
  if (score >= 90) return 100;
  if (score >= 75) return 75;
  if (score >= 60) return 50;
  return 20;
}

int calculateCoinReward({
  required int score,
  required int previousBest,
  required bool isPremium,
  required int streak,
  int quickStars = 0,
}) {
  final baseCoins = baseCoinsForScore(score);
  final firstBonus = isPremium && previousBest == 0 ? 25 : 0;
  final perfectBonus = isPremium && score == 100 ? 50 : 0;
  final streakBonus = isPremium ? math.max(0, math.min(streak * 10, 50)) : 0;
  final improvement = isPremium && previousBest > 0 && score > previousBest
      ? math.max(10, math.min(score - previousBest, 100))
      : 0;
  return baseCoins +
      firstBonus +
      perfectBonus +
      streakBonus +
      improvement +
      quickStars * 5;
}
