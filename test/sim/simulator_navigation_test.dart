import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeiq/sim/sim_screens.dart';
import 'package:lifeiq/state/app_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('briefing starts the playable s3 simulator', (tester) async {
    final app = AppState();
    final router = GoRouter(
      initialLocation: '/sim/s3',
      routes: [
        GoRoute(
          path: '/sim/:id',
          builder: (context, state) => const SimBriefingScreen(),
        ),
        GoRoute(
          path: '/sim/:id/play',
          builder: (context, state) => const SimPlayScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(app.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    expect(find.text('Safe Route simulator'), findsOneWidget);
    final startButton = find.text('Start Safe Route');
    await tester.ensureVisible(startButton);
    await tester.pump();
    await tester.tap(startButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('N01'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('s3-fullscreen-stage'))).height,
      greaterThan(500),
    );
    final sceneImages = tester.widgetList<Image>(find.byType(Image));
    expect(
      sceneImages.any(
        (image) =>
            image.image is AssetImage &&
            (image.image as AssetImage).assetName ==
                'assets/scenarios/s3/s3_intro.jpg',
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  test('simulator completion is persisted and rewarded once', () async {
    final app = AppState();
    await app.load();
    final initialCoins = app.coins;
    final first = await app.recordSimulatorResult(
      id: 's3',
      score: 80,
      dimensionScores: const {'safety': 80},
      badges: const {'Used a Safe Space'},
      quickStars: 1,
      completionId: 'run-1',
    );
    final coinsAfterFirst = app.coins;
    final second = await app.recordSimulatorResult(
      id: 's3',
      score: 80,
      dimensionScores: const {'safety': 80},
      badges: const {'Used a Safe Space'},
      quickStars: 1,
      completionId: 'run-1',
    );

    expect(first.coins, greaterThan(0));
    expect(second.coins, 0);
    expect(app.coins, coinsAfterFirst);
    expect(app.coins, greaterThan(initialCoins));
    expect(app.bestScores['s3_sim'], 80);
    expect(app.scoreHistory['s3_sim'], [80]);
    expect(app.badges, contains('Used a Safe Space'));

    final restored = AppState();
    await restored.load();
    expect(restored.bestScores['s3_sim'], 80);
    expect(restored.scoreHistory['s3_sim'], [80]);
    expect(restored.lastSimulatorResult?['completionId'], 'run-1');
    app.dispose();
    restored.dispose();
  });
}
