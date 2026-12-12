import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeiq/data/expanded_scenarios.dart';
import 'package:lifeiq/models/story.dart';
import 'package:lifeiq/screens/scenario_screens.dart';
import 'package:lifeiq/state/app_state.dart';
import 'package:lifeiq/widgets/scene/scene_backdrop.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(AppState state, String initial) => ChangeNotifierProvider.value(
  value: state,
  child: MaterialApp.router(
    routerConfig: GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, _) => const Scaffold(body: Text('Home page')),
        ),
        GoRoute(
          path: '/intro/:id',
          builder: (context, route) =>
              ScenarioIntroScreen(id: route.pathParameters['id']!),
        ),
        GoRoute(
          path: '/story',
          builder: (context, _) => const SimulationScreen(),
        ),
        GoRoute(
          path: '/debrief/:id/:score',
          builder: (context, _) => const Scaffold(body: Text('Debrief page')),
        ),
      ],
    ),
  ),
);

void _phone(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('scene art stays still and fits the phone', (tester) async {
    _phone(tester);
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await state.startScenario('s1');
    await tester.pumpWidget(_app(state, '/story'));
    await tester.pumpAndSettle();

    // The soft backdrop fills the screen behind everything.
    expect(tester.getSize(find.byType(SceneBackdrop)), const Size(390, 844));
    // The sharp picture is fully on screen and wide enough to read.
    final picture = tester.getRect(find.byType(ScenePicture));
    expect(picture.left, greaterThanOrEqualTo(0));
    expect(picture.right, lessThanOrEqualTo(390));
    expect(picture.top, greaterThanOrEqualTo(0));
    expect(picture.width, greaterThan(340));
    expect(picture.height, greaterThan(180));
    // The top bar stays pinned to the top of the screen.
    expect(
      tester.getCenter(find.byTooltip('Pause and leave')).dy,
      lessThan(80),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rethink choice coaches, the safe choice moves on', (
    tester,
  ) async {
    _phone(tester);
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    final story = expandedScenarios.firstWhere((item) => item.id == 's1');
    final step = story.steps.firstWhere(
      (item) =>
          item.kind == StoryKind.choice &&
          item.choices.any((c) => c.quality == ChoiceQuality.tryAgain),
    );
    await state.startAtStep('s1', step.id);
    final before = state.activeStepIndex;
    await tester.pumpWidget(_app(state, '/story'));
    await tester.pumpAndSettle();

    final retry = step.choices.firstWhere(
      (c) => c.quality == ChoiceQuality.tryAgain,
    );
    await tester.ensureVisible(find.text(retry.text.en));
    await tester.tap(find.text(retry.text.en));
    await tester.pumpAndSettle();
    expect(find.text('Let’s think again'), findsOneWidget);
    expect(state.activeStepIndex, before);

    final best = step.choices.firstWhere(
      (c) => c.quality == ChoiceQuality.best,
    );
    await tester.ensureVisible(find.text(best.text.en));
    await tester.tap(find.text(best.text.en));
    await tester.pumpAndSettle();
    expect(state.activeStepIndex, before + 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the picture hides and shows the story panel', (
    tester,
  ) async {
    _phone(tester);
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await state.startScenario('s1');
    await tester.pumpWidget(_app(state, '/story'));
    await tester.pumpAndSettle();

    final before = tester.getSize(find.byType(ScenePicture));
    await tester.tap(find.byType(ScenePicture));
    await tester.pumpAndSettle();
    expect(find.text('Back to the story'), findsOneWidget);
    // The whole 3:2 picture is now shown, larger than before.
    final whole = tester.getSize(find.byType(ScenePicture));
    expect(whole.width, greaterThanOrEqualTo(before.width - 1));
    expect((whole.width - 8) / (whole.height - 8), closeTo(1.5, .02));

    await tester.tap(find.text('Back to the story'));
    await tester.pumpAndSettle();
    expect(find.text('Back to the story'), findsNothing);
  });

  testWidgets('every story step renders on a small phone without errors', (
    tester,
  ) async {
    _phone(tester, size: const Size(360, 640));
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await state.activatePremium();
    for (final story in expandedScenarios) {
      for (final step in story.steps) {
        await state.startAtStep(story.id, step.id);
        await tester.pumpWidget(_app(state, '/story'));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${story.id} ${step.id}',
        );
      }
    }
  });

  testWidgets('story intro shows the cover and a start button', (tester) async {
    _phone(tester, size: const Size(360, 640));
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await tester.pumpWidget(_app(state, '/intro/s1'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(SceneBackdrop)), const Size(360, 640));
    expect(tester.getRect(find.byType(ScenePicture)).bottom, lessThan(640));
    expect(tester.getCenter(find.byTooltip('Back')).dy, lessThan(80));
    // The start button is always on screen without scrolling.
    expect(tester.getRect(find.text('Start story')).bottom, lessThan(640));
    await tester.tap(find.text('Start story'));
    await tester.pumpAndSettle();
    expect(state.activeScenarioId, 's1');
    expect(find.byType(SimulationScreen), findsOneWidget);
  });

  testWidgets('every step also renders in Urdu on a small phone', (
    tester,
  ) async {
    _phone(tester, size: const Size(360, 640));
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await state.setLanguage(true);
    await state.activatePremium();
    for (final story in expandedScenarios) {
      for (final step in story.steps) {
        await state.startAtStep(story.id, step.id);
        await tester.pumpWidget(_app(state, '/story'));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${story.id} ${step.id}',
        );
      }
    }
  });

  testWidgets('with motion on, a safe choice celebrates then moves on', (
    tester,
  ) async {
    _phone(tester);
    final state = AppState();
    await state.load();
    state.reduceMotion = false;
    final story = expandedScenarios.firstWhere((item) => item.id == 's1');
    final step = story.steps.firstWhere(
      (item) => item.kind == StoryKind.choice,
    );
    await state.startAtStep('s1', step.id);
    final before = state.activeStepIndex;
    await tester.pumpWidget(_app(state, '/story'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final best = step.choices.firstWhere(
      (c) => c.quality == ChoiceQuality.best,
    );
    await tester.ensureVisible(find.text(best.text.en));
    await tester.tap(find.text(best.text.en));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(state.activeStepIndex, before + 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in const [
    Size(320, 568),
    Size(360, 640),
    Size(412, 915),
    Size(800, 1280),
    Size(915, 412),
  ]) {
    testWidgets(
      'scenes fit a ${size.width.toInt()}x${size.height.toInt()} screen',
      (tester) async {
        _phone(tester, size: size);
        final state = AppState();
        await state.load();
        state.reduceMotion = true;
        await state.activatePremium();
        for (final story in expandedScenarios.take(3)) {
          for (final step in story.steps) {
            await state.startAtStep(story.id, step.id);
            await tester.pumpWidget(_app(state, '/story'));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '${story.id} ${step.id}',
            );
            final picture = find.byType(ScenePicture);
            expect(picture, findsOneWidget);
            final rect = tester.getRect(picture);
            expect(rect.left, greaterThanOrEqualTo(0));
            expect(rect.right, lessThanOrEqualTo(size.width));
            expect(
              rect.height,
              greaterThan(100),
              reason: '${story.id} ${step.id}',
            );
          }
        }
      },
    );
  }
}
