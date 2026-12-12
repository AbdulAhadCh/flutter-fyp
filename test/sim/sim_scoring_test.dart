import 'package:flutter_test/flutter_test.dart';
import 'package:lifeiq/core/score_math.dart';
import 'package:lifeiq/sim/sim_models.dart';
import 'package:lifeiq/sim/sim_scoring.dart';

void main() {
  test('perfect confirm run scores 100', () {
    final perfectEvents = {
      'E1': 10,
      'E2': 10,
      'E3': 10,
      'E4': 10,
      'E5': 10,
      'E6': 10,
      'E7': 10,
      'E8': 10,
      'E9': 10,
      'E10': 10,
    };
    final dimensionEarned = {
      'emotional': 10,
      'safety': 30,
      'resilience': 20,
      'communication': 20,
      'social': 20,
    };
    final dimensionPossible = {
      'emotional': 10,
      'safety': 30,
      'resilience': 20,
      'communication': 20,
      'social': 20,
    };

    final score = calculateSafeRoutePracticeScore(
      dimensionEarned: dimensionEarned,
      dimensionPossible: dimensionPossible,
    );
    final tier = safeRouteTier(score);

    expect(perfectEvents.values.every((value) => value == 10), isTrue);
    expect(score, 100);
    expect(tier, 'Gold');
  });

  test('perfect guardEarly run scores 100', () {
    final score = calculateWeightedScore(
      dimensionEarned: const {
        'emotional': 10,
        'safety': 30,
        'resilience': 20,
        'communication': 20,
        'social': 20,
      },
      dimensionPossible: const {
        'emotional': 10,
        'safety': 30,
        'resilience': 20,
        'communication': 20,
        'social': 20,
      },
      weights: safeRouteWeights,
    );

    expect(score, 100);
  });

  test('low run finishes with Practised tier and never below zero', () {
    final score = calculateSafeRoutePracticeScore(
      dimensionEarned: const {
        'emotional': 0,
        'safety': 0,
        'resilience': 6,
        'communication': 0,
        'social': 0,
      },
      dimensionPossible: const {
        'emotional': 10,
        'safety': 30,
        'resilience': 20,
        'communication': 20,
        'social': 20,
      },
    );

    expect(score, greaterThanOrEqualTo(0));
    expect(safeRouteTier(score), 'Practised');
  });

  test('choice and recall score rules are bounded', () {
    expect(scoreChoiceEvent(Quality.best), 10);
    expect(scoreChoiceEvent(Quality.okay), 5);
    expect(scoreChoiceEvent(Quality.retry), 0);
    expect(scoreRedFlags(spotted: 4, shown: 6), 7);
    expect(scoreRecall(correctRows: 5), 10);
    expect(scoreE10(2.9), 6);
  });
}
