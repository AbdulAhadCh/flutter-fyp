import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeiq/screens/scenario_screens.dart';
import 'package:lifeiq/state/app_state.dart';
import 'package:lifeiq/state/story_voice.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('quoted words get the speaker’s voice', () {
    final lines = splitVoiceLines(
      'Uncle Hamza says, “This is our secret.” What do you do?',
      VoiceRole.guide,
    );
    expect(lines, const [
      VoiceLine('Uncle Hamza says,', VoiceRole.guide),
      VoiceLine('This is our secret.', VoiceRole.adult),
      VoiceLine('What do you do?', VoiceRole.guide),
    ]);
  });

  test('a classmate’s words get a child’s voice', () {
    final lines = splitVoiceLines(
      'Bilal shouts, "Give me your lunch!"',
      VoiceRole.narrator,
    );
    expect(lines.last, const VoiceLine('Give me your lunch!', VoiceRole.child));
  });

  test('plain text is one line', () {
    expect(
      splitVoiceLines('Your body belongs to you.', VoiceRole.guide),
      const [VoiceLine('Your body belongs to you.', VoiceRole.guide)],
    );
  });

  testWidgets('voice can be replayed and switched off in the story', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = AppState();
    await state.load();
    state.reduceMotion = true;
    await state.startScenario('s1');
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/story',
            routes: [
              GoRoute(
                path: '/story',
                builder: (context, _) => const SimulationScreen(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(state.voiceOn, isTrue);

    // No speech engine in tests: replaying must stay quiet, not crash.
    await tester.tap(find.byTooltip('Read it again'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Turn voice off'));
    await tester.pumpAndSettle();
    expect(state.voiceOn, isFalse);
    expect(find.byTooltip('Turn voice on'), findsOneWidget);
  });
}
