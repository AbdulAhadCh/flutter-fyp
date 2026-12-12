import 'package:flutter_test/flutter_test.dart';
import 'package:lifeiq/sim/content/safe_route_content.dart';
import 'package:lifeiq/sim/sim_controller.dart';
import 'package:lifeiq/sim/sim_state.dart';

SimController controller({
  SimMode mode = SimMode.realTime,
  int age = 10,
  SimState? resume,
}) {
  return SimController(
    content: safeRouteContent,
    profile: const <String, Object>{},
    mode: mode,
    age: age,
    seed: 7,
    resume: resume,
  );
}

SimState stateAt(String nodeId, {double distance = 12, double pressure = 10}) {
  final state = SimState.initial(seed: 41);
  state.nodeId = nodeId;
  state.distance = distance;
  state.minDistance = distance;
  state.pressure = pressure;
  return state;
}

void completeSafeEnding(SimController game) {
  if (game.s.nodeId == 'N03B') {
    game.choose('tell');
  }
  if (game.s.nodeId == 'N08B') {
    game.continueBeat();
  }
  if (game.s.nodeId == 'N05B') {
    game.tick(20);
  }
  if (game.s.nodeId == 'N09') {
    game.choose('tell');
  }
  if (game.s.nodeId == 'N10') {
    game.continueBeat();
  }
  for (var row = 0; row < 5; row++) {
    final value = switch (row) {
      0 => game.s.traits.shirt.en,
      1 => game.s.traits.headwear.en,
      2 => game.s.traits.carColour.en,
      3 => game.s.traits.carMark.en,
      _ => 'Assalam-o-alaikum',
    };
    game.setRecall(row, value);
  }
  game.submitRecall();
  game.choose('report');
}

void main() {
  test('node start selects a waiting spot before entering live dialogue', () {
    final game = controller();

    game.choose('guardBooth');
    game.tick(5.9);
    expect(game.s.nodeId, 'N01');
    game.tick(0.1);

    expect(game.s.nodeId, 'N03');
    expect(game.s.waitSpot, 'guardBooth');
    expect(game.s.distance, lessThanOrEqualTo(12));
  });

  test(
    'waiting without actions eventually freezes before Kareem gets too close',
    () {
      final game = controller();
      game.choose('guardBooth');
      game.tick(6);

      game.tick(80);

      expect(game.frozen, isTrue);
      expect(game.freezeReason, 'tooClose');
      game.rewind();
      expect(game.s.nodeId, 'N06');
    },
  );

  test('confirm, guardEarly, and tooClose routes all reach N14 safely', () {
    final confirm = controller(resume: stateAt('N03'));
    confirm.act('callAbbu');
    confirm.choose('keep');
    confirm.tick(16);
    confirm.choose('shout');
    confirm.choose('specific');
    confirm.holdShout(3, holding: true);
    confirm.choose('shop');
    completeSafeEnding(confirm);

    final guardEarly = controller(resume: stateAt('N03'));
    guardEarly.act('walkToGuard');
    completeSafeEnding(guardEarly);

    final tooClose = controller(
      resume: stateAt('N03', distance: 2, pressure: 80),
    );
    tooClose.tick(2);
    tooClose.rewind();
    tooClose.choose('shout');
    tooClose.choose('specific');
    tooClose.holdShout(3, holding: true);
    tooClose.choose('shop');
    completeSafeEnding(tooClose);

    expect(confirm.s.nodeId, 'N14');
    expect(guardEarly.s.nodeId, 'N14');
    expect(tooClose.s.nodeId, 'N14');
    expect(confirm.finish().route, 'confirm');
    expect(guardEarly.finish().route, 'guardEarly');
    expect(tooClose.finish().route, 'tooClose');
  });

  test('standing close freezes safely and rewinds into N06', () {
    final game = controller(resume: stateAt('N03', distance: 2, pressure: 80));

    game.tick(2);

    expect(game.frozen, isTrue);
    expect(game.s.flags, contains('tooClose'));
    expect(game.s.route, 'tooClose');
    expect(game.s.distance, greaterThanOrEqualTo(0));
    game.rewind();
    expect(game.s.nodeId, 'N06');
    expect(game.frozen, isFalse);
  });

  test('step backs increase distance and keep it outside the close zone', () {
    final game = controller(resume: stateAt('N03', distance: 4, pressure: 10));
    final initialBrave = game.s.brave;

    game.act('stepBack');
    game.tick(1.2);
    game.act('stepBack');
    game.tick(1.2);
    game.act('stepBack');
    game.tick(1.2);
    game.act('stepBack');

    expect(game.s.distance, greaterThan(7));
    expect(game.s.minDistance, 4);
    expect(game.s.brave, initialBrave + 6);
    expect(game.frozen, isFalse);
  });

  test('retry freezes, disables the choice, and retries without a timer', () {
    final game = controller(resume: stateAt('N04', distance: 10));

    game.choose('go');

    expect(game.frozen, isTrue);
    expect(game.eventScores['E2'], 0);
    game.rewind();
    expect(game.s.disabledOptions, contains('go'));
    expect(game.decisionTimed, isFalse);

    game.choose('call');
    expect(game.s.nodeId, 'N05');
    expect(game.frozen, isFalse);
  });

  test(
    'decision timeout provides a hint, pressure, and approach without scoring',
    () {
      final game = controller(
        resume: stateAt('N04', distance: 10, pressure: 20),
      );
      final beforeDistance = game.s.distance;
      final beforeEarned = Map<String, int>.of(game.s.dimEarned);

      game.tick(20);

      expect(game.frozen, isTrue);
      expect(game.freezeReason, 'timeout');
      expect(game.freezeHint!.en, contains('don’t go'));
      expect(game.s.pressure, greaterThanOrEqualTo(30));
      expect(game.s.distance, lessThan(beforeDistance - 1));
      expect(game.s.dimEarned, beforeEarned);
      game.rewind();
      expect(game.decisionTimed, isFalse);
    },
  );

  test(
    'relaxed mode advances lines on tap without countdown or continuous approach',
    () {
      final game = controller(
        mode: SimMode.relaxed,
        resume: stateAt('N03', distance: 12),
      );
      final startDistance = game.s.distance;

      game.tick(30);
      expect(game.s.distance, startDistance);
      expect(game.decisionTimed, isFalse);

      game.continueBeat();
      expect(game.s.distance, startDistance - 1);
      game.tick(30);
      expect(game.s.distance, startDistance - 1);
    },
  );

  test(
    'checkpoint resumes the saved node with meters and randomized traits',
    () {
      final original = controller(
        resume: stateAt('N05', distance: 6, pressure: 47),
      );
      final checkpoint = original.checkpoint();
      final savedState = SimState.resumeFromCheckpoint(checkpoint)!;
      final resumed = controller(resume: savedState);

      expect(resumed.s.nodeId, 'N05');
      expect(resumed.s.lineIndex, 0);
      expect(resumed.s.distance, 6);
      expect(resumed.s.pressure, 47);
      expect(resumed.s.traits.toJson(), original.s.traits.toJson());
    },
  );

  test(
    'free actions respect cooldowns and roadside guard walk takes three seconds',
    () {
      final game = controller(
        resume: stateAt('N03', distance: 8)..waitSpot = 'roadside',
      );

      game.act('stepBack');
      final afterStepBack = game.s.distance;
      game.act('stepBack');
      expect(game.s.distance, afterStepBack);
      expect(
        game.availableActions.map((action) => action.id),
        isNot(contains('stepBack')),
      );

      game.tick(1.2);
      expect(
        game.availableActions.map((action) => action.id),
        contains('stepBack'),
      );
      game.act('walkToGuard');
      game.tick(2.9);
      expect(game.s.nodeId, 'N03');
      game.tick(0.2);
      expect(game.s.nodeId, 'N03B');
      expect(game.s.route, 'guardEarly');
    },
  );

  test('sayNo is once per run and code-word action routes safely', () {
    final game = controller(resume: stateAt('N03'));
    final initialBrave = game.s.brave;
    final initialPressure = game.s.pressure;

    game.act('sayNo');
    game.act('sayNo');

    expect(game.s.brave, initialBrave + 8);
    expect(game.s.pressure, initialPressure + 5);
    expect(
      game.availableActions.map((action) => action.id),
      isNot(contains('sayNo')),
    );

    game.act('askCodeWord');
    expect(game.s.nodeId, 'N04B');
    expect(game.s.flags, contains('askedCodeWord'));
  });

  test('pause and resume stop and restart real-time world movement', () {
    final game = controller(resume: stateAt('N03', distance: 8));
    game.pause();
    final pausedDistance = game.s.distance;
    final pausedClock = game.s.clock;

    game.tick(10);
    expect(game.s.distance, pausedDistance);
    expect(game.s.clock, pausedClock);

    game.resume();
    game.tick(1);
    expect(game.s.distance, lessThan(pausedDistance));
  });

  test('relaxed shout completes after three taps', () {
    final game = controller(mode: SimMode.relaxed, resume: stateAt('N07b'));

    game.tapShout();
    game.tapShout();
    expect(game.s.nodeId, 'N07b');
    game.tapShout();

    expect(game.s.nodeId, 'N08');
    expect(game.s.flags, contains('shouted'));
    expect(game.s.peopleNearby, 12);
  });

  test('recall options always include each run’s painted traits', () {
    for (var seed = 0; seed < 50; seed++) {
      final state = stateAt('N11')
        ..traits = SimState.initial(seed: seed).traits;
      final game = SimController(
        content: safeRouteContent,
        profile: const <String, Object>{},
        mode: SimMode.realTime,
        age: 10,
        seed: seed,
        resume: state,
      );

      expect(game.recallOptionsForRow(0), contains(game.s.traits.shirt.en));
      expect(game.recallOptionsForRow(1), contains(game.s.traits.headwear.en));
      expect(game.recallOptionsForRow(2), contains(game.s.traits.carColour.en));
      expect(game.recallOptionsForRow(3), contains(game.s.traits.carMark.en));
    }
  });
}
