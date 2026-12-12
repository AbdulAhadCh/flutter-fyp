import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/score_math.dart';
import '../models/story.dart';
import 'sim_models.dart';
import 'sim_scoring.dart';
import 'sim_state.dart';
import 'sim_traits.dart';

enum SimMode { realTime, relaxed }

const Set<String> _mainRedFlags = {
  'knowsName',
  'emergencyStory',
  'familyDetails',
  'hurryToCar',
  'treat',
  'skipTeacher',
};

const Map<String, LocalText> _timeoutHints = {
  'N04': LocalText(
    'Not sure? The safe default is: don’t go, and check with home.',
    'یقین نہیں؟ محفوظ اصول ہے: مت جائیں اور گھر سے تصدیق کریں۔',
  ),
  'N04B': LocalText(
    'Did he say our code word?',
    'کیا اس نے ہمارا کوڈ ورڈ بتایا؟',
  ),
  'N05': LocalText(
    'Would a safe person stop you from calling?',
    'کیا کوئی محفوظ شخص آپ کو فون کرنے سے روکے گا؟',
  ),
  'N06': LocalText(
    'When someone gets close and pushy, it’s time to be loud and move.',
    'جب کوئی قریب آ کر زبردستی کرے تو زور سے بولنے اور ہٹنے کا وقت ہے۔',
  ),
  'N09': LocalText(
    'This grown-up wants to help. What do they need to know?',
    'یہ بڑے مدد کرنا چاہتے ہیں۔ انہیں کیا جاننا ضروری ہے؟',
  ),
  'N03B': LocalText(
    'This grown-up wants to help. What do they need to know?',
    'یہ بڑے مدد کرنا چاہتے ہیں۔ انہیں کیا جاننا ضروری ہے؟',
  ),
  'N12': LocalText(
    'Could telling help other children?',
    'کیا بتانے سے دوسرے بچوں کی مدد ہو سکتی ہے؟',
  ),
};

class SimController extends ChangeNotifier {
  SimController({
    required this.content,
    required this.profile,
    required this.mode,
    required int age,
    int? seed,
    SimState? resume,
  }) : age = age.clamp(6, 15),
       _state = resume == null
           ? SimState.initial(
               seed: seed ?? DateTime.now().millisecondsSinceEpoch,
               codeWord: _profileString(profile, 'codeWord') ?? 'Mango Rocket',
             )
           : SimState.fromJson(resume.toJson()) {
    final resuming = resume != null;
    if (resuming) {
      _state.lineIndex = 0;
      _state.clock = 0;
      _suppressFirstLineEffects = true;
      _tooCloseTriggered = _state.flags.contains('tooClose');
      _saidNo = _state.flags.contains('saidNo');
    }
    _enterNode(
      _state.nodeId,
      recordTimeline: !resuming,
      preserveMeters: resuming,
    );
    if (resuming) _restoreKnownEventScores();
  }

  final Map<String, SimNode> content;
  final dynamic profile;
  final SimMode mode;
  final int age;

  final SimState _state;
  final Map<String, int> _eventScores = {};
  final Map<String, double> _cooldowns = {};

  SimState get s => _state;
  bool get frozen => _frozen;
  bool get paused =>
      _manuallyPaused ||
      frozen ||
      (_waitingForInput && !_decisionTimerActive) ||
      (mode == SimMode.relaxed && _lineStarted && !_walkingToGuard);
  bool get waitingForInput => _waitingForInput;
  bool get decisionTimed => _decisionTimerActive;
  double get decisionTimeRemaining =>
      _decisionTimerActive ? _decisionRemaining : 0;
  double get decisionTimeLimit => _decisionLimit;
  String? get freezeReason => _freezeReason;
  LocalText? get freezeHint => _freezeHint;
  LocalText? get freezeConsequence => _freezeConsequence;
  LocalText? get freezeCoaching => _freezeCoaching;
  LocalText? get feedback => _feedback;
  int get relaxedShoutTaps => _relaxedShoutTaps;
  double get shoutHoldProgress => _shoutHoldElapsed;
  Map<String, int> get eventScores => Map.unmodifiable(_eventScores);
  Map<String, double> get actionCooldowns => Map.unmodifiable(_cooldowns);

  SimNode get currentNode {
    final node = content[_state.nodeId];
    if (node == null) {
      throw StateError('No simulator node with id ${_state.nodeId}');
    }
    return node;
  }

  List<SimAction> get availableActions {
    if (_state.nodeId != 'N03' &&
        _state.nodeId != 'N04' &&
        _state.nodeId != 'N05') {
      return const [];
    }
    if (_manuallyPaused || frozen) return const [];
    return currentNode.actions
        .where((action) => (_cooldowns[action.id] ?? 0) <= 0)
        .where((action) => action.id != 'sayNo' || !_saidNo)
        .where((action) => action.enabledWhen?.call(_state) ?? true)
        .toList(growable: false);
  }

  double get _decisionDuration {
    if (_state.nodeId == 'N08') {
      if (age <= 8) return 12;
      if (age <= 11) return 10;
      return 8;
    }
    if (age <= 8) return 20;
    if (age <= 11) return 15;
    return 10;
  }

  double get _lineMinimum => age <= 8
      ? 3.5
      : age <= 11
      ? 3.0
      : 2.5;

  double get _lineWordFactor => age <= 8
      ? 0.45
      : age <= 11
      ? 0.36
      : 0.30;

  bool _frozen = false;
  bool _manuallyPaused = false;
  bool _waitingForInput = false;
  bool _decisionTimerActive = false;
  bool _decisionUntimed = false;
  bool _lineStarted = false;
  bool _suppressFirstLineEffects = false;
  bool _tooCloseTriggered = false;
  bool _hurryShown = false;
  bool _saidNo = false;
  bool _walkingToGuard = false;
  bool _guardWalkFromRoadside = false;
  bool _decisionGatePassed = false;
  bool _phoneConnected = false;
  bool _snapshotActive = false;
  String? _pendingOptionId;
  String? _pendingFreezeTarget;
  String? _freezeReason;
  String? _freezeKind;
  LocalText? _freezeHint;
  LocalText? _freezeConsequence;
  LocalText? _freezeCoaching;
  LocalText? _feedback;
  double _lineElapsed = 0;
  double _lineDuration = 0;
  double _decisionRemaining = 0;
  double _decisionLimit = 0;
  double _hesitationElapsed = 0;
  double _crowdElapsed = 0;
  double _waitElapsed = 0;
  double _snapshotElapsed = 0;
  double _guardWalkElapsed = 0;
  int _stepBackUsesThisNode = 0;
  double _shoutHoldElapsed = 0;
  int _relaxedShoutTaps = 0;
  int _correctRecallRows = 0;
  final Map<int, String> _recallAnswers = {};

  void tick(double dt) {
    if (dt <= 0 ||
        _manuallyPaused ||
        frozen ||
        (mode == SimMode.relaxed && _lineStarted && !_walkingToGuard) ||
        !dt.isFinite) {
      return;
    }

    var remaining = dt;
    while (remaining > 0 && !_manuallyPaused && !frozen) {
      if (_waitingForInput && !_decisionTimerActive && !_walkingToGuard) break;

      final step = math.min(remaining, 0.05);
      _advanceStep(step);
      remaining -= step;
    }
    notifyListeners();
  }

  void _advanceStep(double dt) {
    final nodeAtStart = _state.nodeId;
    _state.clock += dt;

    for (final id in _cooldowns.keys.toList()) {
      _cooldowns[id] = math.max(0, _cooldowns[id]! - dt);
    }

    if (nodeAtStart == 'N01' && !_waitingForInput) {
      _waitElapsed += dt;
      _crowdElapsed += dt;
      final floor = switch (_state.waitSpot) {
        'guardBooth' => 3,
        'tree' => 2,
        _ => 1,
      };
      while (_crowdElapsed >= 2.5 && _state.peopleNearby > floor) {
        _crowdElapsed -= 2.5;
        _state.peopleNearby--;
      }
    }

    if (nodeAtStart == 'N08B' && _snapshotActive && mode == SimMode.realTime) {
      _snapshotElapsed += dt;
      if (_snapshotElapsed >= 4) {
        _snapshotActive = false;
        _continueAfterSnapshot();
      }
    }

    if (nodeAtStart == _state.nodeId &&
        mode == SimMode.realTime &&
        _lineStarted &&
        !_waitingForInput &&
        !_snapshotActive) {
      _lineElapsed += dt;
      if (_lineElapsed >= _lineDuration) _advanceLine();
    }

    if (nodeAtStart == _state.nodeId &&
        mode == SimMode.realTime &&
        _isApproachNode(nodeAtStart)) {
      final multiplier = nodeAtStart == 'N06' ? 2 : 1;
      _state.distance -= dt * 0.22 * (1 + _state.pressure / 100) * multiplier;
      if (nodeAtStart == 'N06') _state.distance = math.max(2, _state.distance);
      _state.clampMeters();
      _state.minDistance = math.min(_state.minDistance, _state.distance);
    }

    if (nodeAtStart == _state.nodeId && _decisionTimerActive) {
      _hesitationElapsed += dt;
      while (_hesitationElapsed >= 3) {
        _hesitationElapsed -= 3;
        _state.pressure += 5;
        _state.clampMeters();
      }
      _decisionRemaining -= dt;
      if (_decisionRemaining <= 0) {
        _onTimeout();
        return;
      }
    }

    if (nodeAtStart == _state.nodeId &&
        _isTooCloseCheckNode(nodeAtStart) &&
        !_tooCloseTriggered &&
        _state.distance <= 1.5) {
      _triggerTooClose();
      return;
    }

    if (nodeAtStart == 'N01' &&
        !_waitingForInput &&
        _waitElapsed >= (mode == SimMode.realTime ? 6 : 2)) {
      _enterNode('N03');
      return;
    }

    if (_walkingToGuard) {
      _guardWalkElapsed += dt;
      final duration = _guardWalkFromRoadside ? 3.0 : 0.0;
      if (_guardWalkElapsed >= duration) {
        _walkingToGuard = false;
        _finishWalkToGuard();
      }
    }
  }

  void _enterNode(
    String id, {
    bool recordTimeline = true,
    bool preserveMeters = false,
  }) {
    if (!content.containsKey(id)) {
      throw StateError('No simulator node with id $id');
    }
    _state.nodeId = id;
    _state.lineIndex = 0;
    _state.clock = 0;
    _state.disabledOptions.clear();
    _lineElapsed = 0;
    _lineDuration = 0;
    _lineStarted = false;
    _waitingForInput = false;
    _decisionTimerActive = false;
    _decisionUntimed = false;
    _decisionRemaining = 0;
    _decisionLimit = 0;
    _hesitationElapsed = 0;
    _stepBackUsesThisNode = 0;
    _decisionGatePassed = false;
    _phoneConnected = false;
    _snapshotActive = false;
    _snapshotElapsed = 0;
    _feedback = null;
    if (recordTimeline) {
      _state.timeline.add(
        SimTimelineEntry(nodeId: id, kind: content[id]!.kind.name),
      );
    }

    if (id == 'N03' && !preserveMeters) {
      _state.distance = 12;
      _state.minDistance = math.min(_state.minDistance, 12);
      _state.flags.add('kareemAppeared');
    } else if (id == 'N03') {
      _state.flags.add('kareemAppeared');
    } else if (id == 'N04B') {
      _state.flags.add('askedCodeWord');
    } else if (id == 'N03B') {
      _state.route = 'guardEarly';
      _state.safePlace = 'guard';
      _state.flags.addAll({'earlyExit', 'reachedSafePlace'});
      if (!preserveMeters) {
        _recordMainFlags();
        _recordEvent('E2', 'safety', 10);
        _credit('E3', 'safety');
        _credit('E4', 'resilience');
        _credit('E5', 'communication');
        _credit('E6', 'social');
        _state.attempts.putIfAbsent('E2', () => 1);
      }
      _hurryShown = true;
    }

    if (id == 'N01') {
      _waitingForInput = true;
      return;
    }

    if (content[id]!.lines.isEmpty) {
      _onLinesComplete();
    } else {
      _startLine();
    }
  }

  void _startLine() {
    final node = currentNode;
    while (_state.lineIndex < node.lines.length &&
        !_shouldDisplayLine(node, _state.lineIndex)) {
      _state.lineIndex++;
    }

    if (_state.lineIndex >= node.lines.length) {
      _lineStarted = false;
      _onLinesComplete();
      return;
    }

    _lineStarted = true;
    final line = node.lines[_state.lineIndex];
    if (node.id == 'N05' && line.speaker == SimSpeaker.abbu) {
      _phoneConnected = true;
    }
    final applyEffects = !_suppressFirstLineEffects;
    _suppressFirstLineEffects = false;
    _lineElapsed = 0;
    final text = _useUrdu ? line.text.ur : line.text.en;
    final words = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    _lineDuration = math.max(
      _lineMinimum,
      words * _lineWordFactor * (_useUrdu ? 1.15 : 1),
    );

    if (!applyEffects) return;

    if (node.id == 'N03' && line.text.en.startsWith('Beta, hurry up!')) {
      _hurryShown = true;
    }
    if (line.speaker == SimSpeaker.kareem && mode == SimMode.relaxed) {
      _state.distance -= 1;
      _state.clampMeters();
      _state.minDistance = math.min(_state.minDistance, _state.distance);
    }
    _state.pressure += line.pressureDelta;
    if (line.redFlagId != null) {
      _state.flagsShown.add(line.redFlagId!);
      if (line.redFlagId == 'noCodeWord' &&
          _state.flagsSpotted.add(line.redFlagId!)) {
        _state.brave += 10;
      }
    }
    _state.clampMeters();
  }

  bool _shouldDisplayLine(SimNode node, int index) {
    if (node.id == 'N03' && index < node.lines.length) {
      final line = node.lines[index];
      if (line.text.en.startsWith('Beta, hurry up!')) {
        return !_hurryShown && _state.pressure >= 70;
      }
      if (line.text.en.startsWith('Of course you know me!')) {
        return _saidNo;
      }
    }
    return true;
  }

  void _advanceLine() {
    if (!_lineStarted) return;
    _state.lineIndex++;
    _lineStarted = false;

    if (_state.nodeId == 'N05' &&
        _state.lineIndex == 5 &&
        !_decisionGatePassed) {
      _showChoices();
      return;
    }
    _startLine();
  }

  void _onLinesComplete() {
    final node = currentNode;
    switch (node.id) {
      case 'N03':
        _recordMainFlags();
        if (!_walkingToGuard) _enterNode('N04');
        return;
      case 'N05':
        if (_decisionGatePassed) {
          _enterNode('N06');
        } else {
          _showChoices();
        }
        return;
      case 'N05B':
        _state.flags.add('calledAbbu');
        _state.safePlace = 'guard';
        _enterNode('N10');
        return;
      case 'N08B':
        if (mode == SimMode.realTime) {
          _snapshotActive = true;
          _snapshotElapsed = 0;
        } else {
          _waitingForInput = true;
        }
        return;
      case 'N07b':
      case 'N10':
      case 'N11':
      case 'N14':
        _waitingForInput = true;
        return;
      case 'N03B':
      case 'N04':
      case 'N04B':
      case 'N06':
      case 'N07a':
      case 'N08':
      case 'N09':
      case 'N12':
        _showChoices();
        return;
      default:
        if (node.options.isNotEmpty) {
          _showChoices();
        } else if (node.next != null) {
          _enterNode(node.next!);
        } else {
          _waitingForInput = true;
        }
    }
  }

  void _showChoices() {
    _waitingForInput = true;
    if (mode == SimMode.realTime && currentNode.timed && !_decisionUntimed) {
      _decisionTimerActive = true;
      _decisionLimit = currentNode.id == 'N05'
          ? _decisionDuration * 0.7
          : _decisionDuration;
      _decisionRemaining = _decisionLimit;
      _hesitationElapsed = 0;
    }
  }

  bool get _useUrdu {
    final value = _profileValue('isUrdu');
    return value == true;
  }

  dynamic _profileValue(String key) {
    if (profile is Map) return (profile as Map)[key];
    try {
      switch (key) {
        case 'isUrdu':
          return profile.isUrdu;
        case 'childName':
          return profile.childName;
        case 'isPremium':
          return profile.isPremium;
        case 'streak':
          return profile.streak;
        case 'bestScores':
          return profile.bestScores;
        case 'codeWord':
          return profile.codeWord;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static String? _profileString(dynamic profile, String key) {
    if (profile is Map) {
      final value = profile[key];
      return value?.toString();
    }
    try {
      if (key == 'codeWord') return profile.codeWord?.toString();
    } catch (_) {
      return null;
    }
    return null;
  }

  bool _isApproachNode(String id) =>
      id == 'N03' || id == 'N04' || id == 'N05' || id == 'N06';

  bool _isTooCloseCheckNode(String id) =>
      id == 'N03' || id == 'N04' || (id == 'N05' && !_phoneConnected);

  void _triggerTooClose() {
    if (_tooCloseTriggered) return;
    _tooCloseTriggered = true;
    _state.route = 'tooClose';
    _state.flags.add('tooClose');
    if (_state.nodeId == 'N03') _recordMainFlags();
    _freeze(
      kind: 'tooClose',
      reason: 'tooClose',
      hint: const LocalText(
        'He is very close now. When someone this close is pushing you, stop talking and get away to people.',
        'وہ اب بہت قریب ہے۔ جب اتنا قریب کوئی زبردستی کرے تو بات بند کریں اور لوگوں کی طرف جائیں۔',
      ),
      targetNode: 'N06',
    );
  }

  void _onTimeout() {
    _decisionTimerActive = false;
    _decisionRemaining = 0;
    _state.pressure += 10;
    if (_isApproachNode(_state.nodeId)) {
      _state.distance -= 1;
      if (_state.nodeId == 'N06') {
        _state.distance = math.max(2, _state.distance);
      }
      _state.clampMeters();
      _state.minDistance = math.min(_state.minDistance, _state.distance);
    }
    _freeze(
      kind: 'timeout',
      reason: 'timeout',
      hint: _timeoutHints[_state.nodeId],
    );
  }

  void _freeze({
    required String kind,
    required String reason,
    LocalText? hint,
    LocalText? consequence,
    LocalText? coaching,
    String? targetNode,
  }) {
    _frozen = true;
    _freezeKind = kind;
    _freezeReason = reason;
    _freezeHint = hint;
    _freezeConsequence = consequence;
    _freezeCoaching = coaching;
    _pendingFreezeTarget = targetNode;
    _decisionTimerActive = false;
    _waitingForInput = true;
  }

  void rewind() {
    if (!_frozen) return;

    final kind = _freezeKind;
    final target = _pendingFreezeTarget;
    final optionId = _pendingOptionId;
    if (kind == 'retry' && optionId != null) {
      _state.disabledOptions.add(optionId);
    }

    _frozen = false;
    _freezeKind = null;
    _freezeReason = null;
    _freezeHint = null;
    _freezeConsequence = null;
    _freezeCoaching = null;
    _pendingOptionId = null;
    _pendingFreezeTarget = null;
    _decisionRemaining = 0;
    _decisionTimerActive = false;
    _decisionUntimed = true;

    if (target != null) {
      _enterNode(target);
    } else {
      _waitingForInput = true;
      _lineStarted = false;
      _lineElapsed = 0;
      _decisionGatePassed = true;
    }
    notifyListeners();
  }

  void pause() {
    if (_manuallyPaused) return;
    _manuallyPaused = true;
    notifyListeners();
  }

  void resume() {
    if (!_manuallyPaused || frozen) return;
    _manuallyPaused = false;
    notifyListeners();
  }

  void choose(String optionId) {
    if (_manuallyPaused || frozen) return;

    if (_state.nodeId == 'N01') {
      _chooseWaitSpot(optionId);
      return;
    }

    final node = currentNode;
    SimOption? option;
    for (final candidate in node.options) {
      if (candidate.id == optionId) {
        option = candidate;
        break;
      }
    }
    if (option == null || _state.disabledOptions.contains(option.id)) return;

    if (!_waitingForInput) _showChoices();
    _decisionTimerActive = false;
    _waitingForInput = false;
    _feedback = option.coaching;

    final wasFirstAttempt =
        node.scoreEvent == null ||
        (_state.attempts[node.scoreEvent!] ?? 0) == 0;
    if (node.scoreEvent != null) {
      _state.attempts.update(
        node.scoreEvent!,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      if (wasFirstAttempt) {
        _recordEvent(
          node.scoreEvent!,
          node.scoreDimension ?? 'safety',
          scoreChoiceEvent(option.quality),
        );
      }
    }

    if (option.quality == Quality.best) {
      _state.brave += 15;
      if (_decisionLimit > 0 &&
          _decisionRemaining >= _decisionLimit * 0.6 &&
          _state.quickStars < 5) {
        _state.quickStars++;
      }
    } else if (option.quality == Quality.okay) {
      _state.brave += 5;
    }
    _applyEffect(option.effect);
    _state.clampMeters();

    if (option.quality == Quality.retry) {
      _pendingOptionId = option.id;
      _freeze(
        kind: 'retry',
        reason: 'retry',
        consequence: option.consequence,
        coaching: option.coaching,
      );
      notifyListeners();
      return;
    }

    _onChoiceAccepted(node, option);
    notifyListeners();
  }

  void _chooseWaitSpot(String id) {
    if (id != 'guardBooth' && id != 'tree' && id != 'roadside') return;
    _state.waitSpot = id;
    if (id == 'guardBooth') _state.brave += 5;
    _state.clampMeters();
    _waitingForInput = false;
    _waitElapsed = 0;
    _crowdElapsed = 0;
    _state.lineIndex = 1;
    notifyListeners();
  }

  void _onChoiceAccepted(SimNode node, SimOption option) {
    final id = node.id;

    if (id == 'N04' && option.id == 'call') {
      _state.flags.add('calledAbbu');
      _state.pressure -= 15;
    } else if (id == 'N04' && option.id == 'code') {
      _state.flags.add('askedCodeWord');
      _state.pressure -= 15;
    } else if (id == 'N09' && option.id == 'tell') {
      _state.flags.add('toldHelper');
    } else if (id == 'N12' && option.id == 'report') {
      _state.flags.add('reported');
    }
    if (id == 'N04' && (option.id == 'call' || option.id == 'code')) {
      _state.clampMeters();
    }

    if (id == 'N05') {
      _decisionGatePassed = true;
      _state.lineIndex = option.id == 'proof' ? 4 : 5;
      _startLine();
      return;
    }

    if (id == 'N07a') {
      _enterNode('N07b');
      return;
    }

    if (id == 'N08') {
      _state.safePlace = option.id == 'gate' ? 'guard' : 'shop';
      _state.flags.add('reachedSafePlace');
    }

    if (id == 'N03B' && (option.id == 'tell' || option.id == 'quiet')) {
      _state.safePlace = 'guard';
    }

    final next = option.next ?? node.next;
    if (next != null) {
      if (id == 'N12' && next == 'N14') _creditEndDistance();
      _enterNode(next);
    } else {
      _waitingForInput = true;
    }
  }

  void _applyEffect(SimEffect effect) {
    _state.distance += effect.distance;
    _state.pressure += effect.pressure;
    _state.brave += effect.brave;
    _state.flags.addAll(effect.setFlags);
    _state.clampMeters();
    _state.minDistance = math.min(_state.minDistance, _state.distance);
  }

  void act(String actionId) {
    if (_manuallyPaused || frozen || _walkingToGuard) return;
    if (_state.nodeId != 'N03' &&
        _state.nodeId != 'N04' &&
        _state.nodeId != 'N05') {
      return;
    }
    final node = currentNode;
    SimAction? action;
    for (final candidate in node.actions) {
      if (candidate.id == actionId) {
        action = candidate;
        break;
      }
    }
    if (action == null ||
        (_cooldowns[action.id] ?? 0) > 0 ||
        !(action.enabledWhen?.call(_state) ?? true)) {
      return;
    }

    if (action.id == 'stepBack') {
      _stepBackUsesThisNode++;
      _applyEffect(
        SimEffect(
          distance: action.effect.distance,
          pressure: action.effect.pressure,
          brave: _stepBackUsesThisNode <= 3 ? action.effect.brave : 0,
          setFlags: action.effect.setFlags,
        ),
      );
      _cooldowns[action.id] = action.cooldown;
      notifyListeners();
      return;
    }

    if (action.id == 'sayNo') {
      if (_saidNo) return;
      _saidNo = true;
      _state.flags.add('saidNo');
      _applyEffect(action.effect);
      _cooldowns[action.id] = action.cooldown;
      notifyListeners();
      return;
    }

    if (action.id == 'walkToGuard') {
      _state.pressure -= 15;
      _state.clampMeters();
      _guardWalkFromRoadside = _state.waitSpot == 'roadside';
      _guardWalkElapsed = 0;
      _walkingToGuard = true;
      if (!_guardWalkFromRoadside) _finishWalkToGuard();
      notifyListeners();
      return;
    }

    if (action.id == 'callAbbu') {
      final beforeK6 = !_state.flagsShown.contains('hurryToCar');
      final currentLine = _lineStarted &&
              currentNode.id == 'N03' &&
              currentNode.lines[_state.lineIndex].redFlagId == 'hurryToCar'
          ? true
          : false;
      if (_state.flags.contains('calledAbbu') && _state.nodeId == 'N05') {
        return;
      }
      if (_state.nodeId == 'N03') _recordMainFlags();
      _state.flags.add('calledAbbu');
      _state.pressure -= 15;
      _state.clampMeters();
      if (_state.nodeId == 'N03' &&
          (beforeK6 || currentLine) &&
          _state.quickStars < 5) {
        _state.quickStars++;
      }
      if (_state.nodeId == 'N03' || _state.nodeId == 'N04') {
        _recordEvent('E2', 'safety', 10);
        _state.attempts.putIfAbsent('E2', () => 1);
        _enterNode('N05');
      }
      notifyListeners();
      return;
    }

    if (action.id == 'askCodeWord') {
      if (_state.nodeId == 'N03') _recordMainFlags();
      _state.flags.add('askedCodeWord');
      _state.pressure -= 15;
      _state.clampMeters();
      if (_state.nodeId == 'N03' || _state.nodeId == 'N04') {
        _recordEvent('E2', 'safety', 10);
        _state.attempts.putIfAbsent('E2', () => 1);
        _enterNode('N04B');
      }
      notifyListeners();
      return;
    }

    _applyEffect(action.effect);
    if (action.cooldown > 0) _cooldowns[action.id] = action.cooldown;
    if (action.jumpTo != null) _enterNode(action.jumpTo!);
    notifyListeners();
  }

  void _finishWalkToGuard() {
    _walkingToGuard = false;
    if (_state.nodeId == 'N03') _recordMainFlags();
    if (_state.nodeId == 'N04') {
      _recordEvent('E2', 'safety', 5);
      _state.attempts.update('E2', (value) => value + 1, ifAbsent: () => 1);
    }
    if (_state.nodeId == 'N05') {
      _recordEvent('E3', 'safety', 10);
      _state.attempts.update('E3', (value) => value + 1, ifAbsent: () => 1);
    }
    _state.route = 'guardEarly';
    _state.safePlace = 'guard';
    _state.flags.addAll({'earlyExit', 'reachedSafePlace'});
    _enterNode('N03B');
  }

  void spotFlag(int lineIndex) {
    if (_manuallyPaused || frozen) return;
    final node = currentNode;
    if (lineIndex < 0 ||
        lineIndex >= node.lines.length ||
        lineIndex != _state.lineIndex) {
      return;
    }
    final line = node.lines[lineIndex];
    final id = line.redFlagId;
    if (id == null) {
      _feedback = const LocalText(
        'That’s just small talk. Keep listening.',
        'یہ صرف عام بات ہے۔ سنتے رہیں۔',
      );
      notifyListeners();
      return;
    }
    if (!_state.flagsShown.contains(id)) return;
    if (_state.flagsSpotted.add(id)) {
      _state.brave += 10;
      _state.clampMeters();
      _feedback = line.flagLabel;
      notifyListeners();
    }
  }

  void holdShout(double dt, {required bool holding}) {
    if (_manuallyPaused || frozen || _state.nodeId != 'N07b') return;
    if (!holding) {
      _shoutHoldElapsed = 0;
      notifyListeners();
      return;
    }
    if (mode == SimMode.relaxed || dt <= 0 || !dt.isFinite) return;
    _shoutHoldElapsed += dt;
    final required = 1.8 - (_state.brave / 100) * 0.8;
    if (_shoutHoldElapsed >= required) {
      _completeShout();
    } else {
      notifyListeners();
    }
  }

  void tapShout() {
    if (_manuallyPaused ||
        frozen ||
        mode != SimMode.relaxed ||
        _state.nodeId != 'N07b') {
      return;
    }
    _relaxedShoutTaps++;
    if (_relaxedShoutTaps >= 3) {
      _completeShout();
    } else {
      notifyListeners();
    }
  }

  void _completeShout() {
    if (_state.flags.contains('shouted')) return;
    _state.flags.add('shouted');
    _state.peopleNearby += 4;
    _state.brave += 20;
    _state.clampMeters();
    _shoutHoldElapsed = 0;
    _relaxedShoutTaps = 0;
    _enterNode('N08');
    notifyListeners();
  }

  void pickRunTarget(String id) {
    if (_state.nodeId != 'N08') return;
    choose(id);
  }

  void setRecall(int row, String value) {
    if (row < 0 || row > 4 || _state.nodeId != 'N11') return;
    _recallAnswers[row] = value;
    final key = _recallKey(row);
    _state.recalled[key] = value;
    notifyListeners();
  }

  List<String> recallOptionsForRow(int row) {
    final options = switch (row) {
      0 => SimTraitValues.shirts.map((trait) => trait.en).toList(),
      1 => SimTraitValues.headwear.map((trait) => trait.en).toList(),
      2 => SimTraitValues.carColours.map((trait) => trait.en).toList(),
      3 => SimTraitValues.carMarks.map((trait) => trait.en).toList(),
      4 => <String>[
        'Assalam-o-alaikum',
        'The traffic is terrible today',
        'Your Abbu sent me',
        'Come quickly, the car is right there',
      ],
      _ => <String>[],
    };
    final expected = _expectedRecall(row);
    if (expected != null && !options.contains(expected)) {
      options.insert(0, expected);
    }
    return List.unmodifiable(options);
  }

  void submitRecall() {
    if (_state.nodeId != 'N11') return;
    _correctRecallRows = 0;
    for (var row = 0; row < 5; row++) {
      if (_recallAnswers[row] == _expectedRecall(row)) _correctRecallRows++;
    }
    _recordEvent(
      'E8',
      'communication',
      scoreRecall(correctRows: _correctRecallRows),
    );
    _enterNode('N12');
    notifyListeners();
  }

  String _recallKey(int row) => switch (row) {
    0 => 'shirt',
    1 => 'headwear',
    2 => 'carColour',
    3 => 'carMark',
    _ => 'firstWords',
  };

  String? _expectedRecall(int row) => switch (row) {
    0 => _state.traits.shirt.en,
    1 => _state.traits.headwear.en,
    2 => _state.traits.carColour.en,
    3 => _state.traits.carMark.en,
    4 => 'Assalam-o-alaikum',
    _ => null,
  };

  void continueBeat() {
    if (_manuallyPaused || frozen) return;
    if (mode == SimMode.relaxed &&
        _lineStarted &&
        !_waitingForInput &&
        currentNode.lines.isNotEmpty) {
      _advanceLine();
      notifyListeners();
      return;
    }

    if (_state.nodeId == 'N08B') {
      _snapshotActive = false;
      _continueAfterSnapshot();
    } else if (_state.nodeId == 'N10') {
      _enterNode('N11');
    } else if (currentNode.kind == SimNodeKind.scene &&
        currentNode.options.isEmpty) {
      final next = currentNode.next;
      if (next != null) {
        _enterNode(next);
      } else {
        _waitingForInput = true;
      }
    } else if (_state.nodeId == 'N14') {
      _waitingForInput = true;
    }
    notifyListeners();
  }

  void _continueAfterSnapshot() {
    if (_state.route == 'guardEarly') {
      _enterNode('N05B');
    } else {
      _enterNode('N09');
    }
  }

  void _recordMainFlags() {
    final shown = _mainRedFlags.where(_state.flagsShown.contains).length;
    final spotted = _mainRedFlags.where(_state.flagsSpotted.contains).length;
    if (!_eventScores.containsKey('E1') &&
        (_state.dimPossible['emotional'] ?? 0) > 0) {
      _eventScores['E1'] = scoreRedFlags(spotted: spotted, shown: shown);
      return;
    }
    _recordEvent(
      'E1',
      'emotional',
      scoreRedFlags(spotted: spotted, shown: shown),
    );
  }

  void _recordEvent(String event, String dimension, int score) {
    if (_eventScores.containsKey(event)) return;
    _eventScores[event] = score.clamp(0, 10);
    _state.dimPossible.update(
      dimension,
      (value) => value + 10,
      ifAbsent: () => 10,
    );
    _state.dimEarned.update(
      dimension,
      (value) => value + _eventScores[event]!,
      ifAbsent: () => _eventScores[event]!,
    );
  }

  void _credit(String event, String dimension) {
    _recordEvent(event, dimension, 10);
  }

  void _creditEndDistance() {
    if (!_eventScores.containsKey('E10') &&
        (_state.dimPossible['resilience'] ?? 0) >= 20 &&
        _state.timeline.any((entry) => entry.nodeId == 'N14')) {
      _eventScores['E10'] = scoreEndDistance(_state.minDistance);
      return;
    }
    _recordEvent('E10', 'resilience', scoreEndDistance(_state.minDistance));
  }

  void _restoreKnownEventScores() {
    if ((_state.dimPossible['emotional'] ?? 0) > 0) {
      final shown = _mainRedFlags.where(_state.flagsShown.contains).length;
      final spotted = _mainRedFlags.where(_state.flagsSpotted.contains).length;
      _eventScores['E1'] = scoreRedFlags(spotted: spotted, shown: shown);
    }

    final e2Attempts = _state.attempts['E2'] ?? 0;
    if (e2Attempts > 0 && (_state.dimPossible['safety'] ?? 0) > 0) {
      if (e2Attempts > 1) {
        _eventScores['E2'] = 0;
      } else if (_state.flags.contains('calledAbbu') ||
          _state.flags.contains('askedCodeWord')) {
        _eventScores['E2'] = 10;
      } else if (_state.route == 'guardEarly') {
        _eventScores['E2'] = _state.timeline.any(
          (entry) => entry.nodeId == 'N04',
        )
            ? 5
            : 10;
      }
    } else if (_state.route == 'guardEarly' &&
        (_state.dimPossible['safety'] ?? 0) > 0) {
      _eventScores['E2'] = _state.timeline.any(
        (entry) => entry.nodeId == 'N04',
      )
          ? 5
          : 10;
    }

    final e9Attempts = _state.attempts['E9'] ?? 0;
    if (e9Attempts > 0 && _state.flags.contains('reported')) {
      _eventScores['E9'] = e9Attempts == 1 ? 10 : 0;
    }

    if ((_state.dimPossible['resilience'] ?? 0) >= 20 &&
        _state.timeline.any((entry) => entry.nodeId == 'N14')) {
      _eventScores['E10'] = scoreEndDistance(_state.minDistance);
    }
  }

  SimResult finish() {
    _recordMainFlags();
    _creditEndDistance();

    final score = calculateSafeRoutePracticeScore(
      dimensionEarned: _state.dimEarned,
      dimensionPossible: _state.dimPossible,
    );
    final dimensionScores = calculateDimensionScores(
      dimensionEarned: _state.dimEarned,
      dimensionPossible: _state.dimPossible,
    );

    final badges = <String>{};
    final spottedMain = _mainRedFlags
        .where(_state.flagsSpotted.contains)
        .length;
    if (spottedMain >= 4) badges.add('Stranger Recognized');
    if ((_state.flags.contains('calledAbbu') ||
            _state.flags.contains('askedCodeWord')) &&
        _eventScores['E2'] == 10) {
      badges.add('Called to Confirm');
    }
    if (_state.flags.contains('shouted') && _state.route != 'guardEarly') {
      badges.add('Made Noise');
    }
    if (_state.flags.contains('reachedSafePlace') ||
        _state.route == 'guardEarly') {
      badges.add('Used a Safe Space');
    }
    if (_state.flags.contains('reported') && _eventScores['E9'] == 10) {
      badges.add('Reported It');
    }
    if (_state.flags.contains('askedCodeWord')) badges.add('Code Word Keeper');

    final bestScores = _profileValue('bestScores');
    var previousBest = 0;
    if (bestScores is Map) {
      final value = bestScores['s3_sim'];
      if (value is num) previousBest = value.toInt();
    }
    final isPremium = _profileValue('isPremium') == true;
    final streakValue = _profileValue('streak');
    final streak = streakValue is num ? streakValue.toInt() : 0;
    final coins = calculateSimulatorCoins(
      score: score,
      previousBest: previousBest,
      isPremium: isPremium,
      streak: streak,
      quickStars: _state.quickStars.clamp(0, 5),
    );

    return SimResult(
      score: score,
      dimensionScores: dimensionScores,
      eventScores: Map.unmodifiable(_eventScores),
      badges: badges,
      tier: safeRouteTier(score),
      coins: coins,
      route: _state.route,
    );
  }

  Map<String, dynamic> checkpoint() => _state.checkpoint();
}
