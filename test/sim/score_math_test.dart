import 'package:flutter_test/flutter_test.dart';
import 'package:lifeiq/core/score_math.dart';

void main() {
  test('weighted practice score matches AppState formula', () {
    final score = calculateWeightedScore(
      dimensionEarned: const {
        'safety': 30,
        'resilience': 20,
        'social': 10,
        'communication': 10,
        'emotional': 10,
      },
      dimensionPossible: const {
        'safety': 30,
        'resilience': 20,
        'social': 10,
        'communication': 10,
        'emotional': 10,
      },
      weights: safeRouteWeights,
    );

    expect(score, 100);
  });

  test('weighted formula falls back to earned and possible points', () {
    final score = calculateWeightedScore(
      dimensionEarned: const {},
      dimensionPossible: const {},
      weights: safeRouteWeights,
      earnedPoints: 5,
      possiblePoints: 10,
    );

    expect(score, 50);
  });

  test('base coins and bonuses match existing rewards', () {
    expect(baseCoinsForScore(100), 100);
    expect(baseCoinsForScore(75), 75);
    expect(baseCoinsForScore(60), 50);
    expect(baseCoinsForScore(59), 20);

    expect(
      calculateCoinReward(
        score: 100,
        previousBest: 0,
        isPremium: true,
        streak: 4,
      ),
      215,
    );
  });
}
