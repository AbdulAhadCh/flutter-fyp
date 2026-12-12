import 'package:flutter/material.dart';

import '../models/story.dart';
import 'sim_state.dart';

enum SimNodeKind {
  freeRoam,
  liveDialogue,
  timedChoice,
  phoneCall,
  shoutPick,
  holdAction,
  runMap,
  snapshot,
  breathing,
  recall,
  scene,
  ending,
}

enum SimSpeaker { story, dost, child, kareem, guard, shopkeeper, abbu }

enum Quality { best, okay, retry }

enum Expression {
  neutral,
  smile,
  forcedSmile,
  impatient,
  worried,
  unsure,
  determined,
  shouting,
  relieved,
  talking,
  kind,
}

class SimLine {
  const SimLine({
    required this.speaker,
    required this.text,
    this.redFlagId,
    this.flagLabel,
    this.pressureDelta = 0,
    this.npcFace,
  });

  final SimSpeaker speaker;
  final LocalText text;
  final String? redFlagId;
  final LocalText? flagLabel;
  final double pressureDelta;
  final Expression? npcFace;
}

class SimOption {
  const SimOption({
    required this.id,
    required this.text,
    required this.quality,
    this.coaching,
    this.consequence,
    this.next,
    this.effect = const SimEffect(),
  });

  final String id;
  final LocalText text;
  final Quality quality;
  final LocalText? coaching;
  final LocalText? consequence;
  final String? next;
  final SimEffect effect;
}

class SimAction {
  const SimAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.cooldown,
    this.effect = const SimEffect(),
    this.jumpTo,
    this.enabledWhen,
  });

  final String id;
  final LocalText label;
  final IconData icon;
  final double cooldown;
  final SimEffect effect;
  final String? jumpTo;
  final bool Function(SimState s)? enabledWhen;
}

class SimEffect {
  const SimEffect({
    this.distance = 0,
    this.pressure = 0,
    this.brave = 0,
    this.setFlags = const {},
  });

  final double distance;
  final double pressure;
  final double brave;
  final Set<String> setFlags;
}

class SimNode {
  const SimNode({
    required this.id,
    required this.kind,
    required this.camera,
    this.lines = const [],
    this.prompt,
    this.options = const [],
    this.actions = const [],
    this.scoreEvent,
    this.scoreDimension,
    this.timed = false,
    this.next,
  });

  final String id;
  final SimNodeKind kind;
  final String camera;
  final List<SimLine> lines;
  final LocalText? prompt;
  final List<SimOption> options;
  final List<SimAction> actions;
  final String? scoreEvent;
  final String? scoreDimension;
  final bool timed;
  final String? next;
}
