import '../core/score_math.dart';
import 'sim_models.dart';

const Map<String, double> safeRouteScoreWeights = safeRouteWeights;

int scoreChoiceEvent(Quality quality) {
  return switch (quality) {
    Quality.best => 10,
    Quality.okay => 5,
    Quality.retry => 0,
  };
}

int scoreChoice(Quality quality) => scoreChoiceEvent(quality);

int scoreRedFlags({required int spotted, required int shown}) {
  if (shown < 2) return 0;
  final boundedShown = shown.clamp(2, 6).toInt();
  final boundedSpotted = spotted.clamp(0, boundedShown).toInt();
  return (10 * boundedSpotted / boundedShown).round().clamp(0, 10).toInt();
}

int scoreE1({required int spotted, required int shown}) =>
    scoreRedFlags(spotted: spotted, shown: shown);

int scoreRecall({required int correctRows}) =>
    (correctRows.clamp(0, 5).toInt() * 2).clamp(0, 10).toInt();

int scoreE8({required int correctRows}) =>
    scoreRecall(correctRows: correctRows);

int scoreEndDistance(double minDistance) => minDistance >= 3.0 ? 10 : 6;

int scoreE10(double minDistance) => scoreEndDistance(minDistance);

int calculateSafeRoutePracticeScore({
  required Map<String, int> dimensionEarned,
  required Map<String, int> dimensionPossible,
  int earnedPoints = 0,
  int possiblePoints = 0,
}) {
  return calculateWeightedScore(
    dimensionEarned: dimensionEarned,
    dimensionPossible: dimensionPossible,
    weights: safeRouteWeights,
    earnedPoints: earnedPoints,
    possiblePoints: possiblePoints,
  );
}

String safeRouteTier(int score) {
  if (score >= 85) return 'Gold';
  if (score >= 60) return 'Silver';
  return 'Practised';
}

String calculateEndingTier(int score) => safeRouteTier(score);

Set<String> calculateSafeRouteBadges({
  required Set<String> flags,
  required Map<String, int> eventScores,
  required String route,
}) {
  final badges = <String>{};
  final e1 = eventScores['E1'] ?? 0;
  if (e1 >= 7) badges.add('Stranger Recognized');
  final e2 = eventScores['E2'] ?? 0;
  if ((flags.contains('calledAbbu') || flags.contains('askedCodeWord')) &&
      e2 == 10) {
    badges.add('Called to Confirm');
  }
  if (flags.contains('shouted') && route != 'guardEarly') {
    badges.add('Made Noise');
  }
  if (flags.contains('reachedSafePlace') || route == 'guardEarly') {
    badges.add('Used a Safe Space');
  }
  if (flags.contains('reported') && (eventScores['E9'] ?? 0) == 10) {
    badges.add('Reported It');
  }
  if (flags.contains('askedCodeWord')) badges.add('Code Word Keeper');
  return badges;
}

Set<String> calculateBadges({
  required Set<String> flags,
  required Map<String, int> eventScores,
  required String route,
}) {
  return calculateSafeRouteBadges(
    flags: flags,
    eventScores: eventScores,
    route: route,
  );
}

int calculateSimulatorCoins({
  required int score,
  required int previousBest,
  required bool isPremium,
  required int streak,
  int quickStars = 0,
}) {
  return calculateCoinReward(
    score: score,
    previousBest: previousBest,
    isPremium: isPremium,
    streak: streak,
    quickStars: quickStars,
  );
}

class SimResult {
  const SimResult({
    required this.score,
    required this.dimensionScores,
    required this.eventScores,
    required this.badges,
    required this.tier,
    required this.coins,
    required this.route,
  });

  final int score;
  final Map<String, int> dimensionScores;
  final Map<String, int> eventScores;
  final Set<String> badges;
  final String tier;
  final int coins;
  final String route;
}
