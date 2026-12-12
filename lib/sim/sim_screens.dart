import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/motion.dart';
import '../state/app_state.dart';
import '../widgets/life_widgets.dart';
import 'content/safe_route_content.dart';
import 'sim_controller.dart';
import 'sim_models.dart';
import 'sim_scoring.dart';
import 'sim_state.dart';

const _simTeal = Color(0xFF16877F);
const _simNavy = Color(0xFF233650);
const _simCream = Color(0xFFFFF8E9);

String _localizedCodeWord(String codeWord, bool isUrdu) {
  if (!isUrdu) return codeWord;
  return switch (codeWord) {
    'Mango Rocket' => 'آم راکٹ',
    'Blue Tiger' => 'نیلا شیر',
    'Chai Cloud' => 'چائے بادل',
    _ => codeWord,
  };
}

class SimBriefingScreen extends StatefulWidget {
  const SimBriefingScreen({super.key});

  @override
  State<SimBriefingScreen> createState() => _SimBriefingScreenState();
}

class _SimBriefingScreenState extends State<SimBriefingScreen> {
  SimMode _mode = SimMode.realTime;
  String _codeWord = 'Mango Rocket';
  bool _modeInitialized = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!_modeInitialized) {
      _mode = app.childAge <= 8 ? SimMode.relaxed : SimMode.realTime;
      _modeInitialized = true;
    }
    final ur = app.isUrdu;
    final checkpoint = app.simulatorCheckpoint;
    return Scaffold(
      backgroundColor: _simCream,
      appBar: AppBar(
        backgroundColor: _simCream,
        title: Text(app.tr('Safe Route simulator', 'محفوظ راستے کا سمیولیٹر')),
        actions: [
          IconButton(
            tooltip: app.tr('Help', 'مدد'),
            onPressed: () => _showSimHelp(context, ur),
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: const SafeRoutePreview(height: 190),
                ),
                const SizedBox(height: 18),
                Text(
                  app.tr(
                    'Practise a safe choice, at your pace.',
                    'اپنی رفتار سے محفوظ انتخاب کی مشق کریں۔',
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  app.tr(
                    'This is a practice game. You can pause, leave, or ask for help whenever you like.',
                    'یہ مشق کا کھیل ہے۔ آپ جب چاہیں روک سکتے ہیں، باہر جا سکتے ہیں یا مدد لے سکتے ہیں۔',
                  ),
                ),
                const SizedBox(height: 18),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        app.tr('Choose your pace', 'اپنی رفتار منتخب کریں'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<SimMode>(
                        segments: [
                          ButtonSegment(
                            value: SimMode.realTime,
                            icon: const Icon(Icons.timer_outlined),
                            label: Text(app.tr('Real-time', 'حقیقی وقت')),
                          ),
                          ButtonSegment(
                            value: SimMode.relaxed,
                            icon: const Icon(Icons.self_improvement_rounded),
                            label: Text(app.tr('Relaxed', 'آرام سے')),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (value) =>
                            setState(() => _mode = value.first),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        app.tr('Family code word', 'گھر والوں کا خفیہ لفظ'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final code in [
                            ('Mango Rocket', 'آم راکٹ'),
                            ('Blue Tiger', 'نیلا شیر'),
                            ('Chai Cloud', 'چائے بادل'),
                          ])
                            ChoiceChip(
                              label: Text(ur ? code.$2 : code.$1),
                              selected: _codeWord == code.$1,
                              onSelected: (_) =>
                                  setState(() => _codeWord = code.$1),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        app.tr('How to play', 'کھیلنے کا طریقہ'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        app.tr(
                          'Listen for clues, stay near trusted grown-ups, and choose what feels safe. In real-time mode, choices may have a gentle timer.',
                          'اشارے سنیں، قابلِ اعتماد بڑوں کے قریب رہیں، اور محفوظ انتخاب کریں۔ حقیقی وقت میں انتخاب کے لیے مختصر وقت مل سکتا ہے۔',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SoftCard(
                  color: const Color(0xFFE5F5EF),
                  child: Text(
                    app.tr(
                      'A trusted grown-up can help you practise. You can pause, leave, or start again whenever you like.',
                      'کسی قابلِ اعتماد بڑے کے ساتھ مشق کریں۔ اس کھیل میں کوئی انتخاب آپ کو نقصان نہیں پہنچا سکتا۔',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (checkpoint != null) ...[
                  FilledButton.icon(
                    onPressed: () => context.go(
                      '/sim/s3/play?mode=${_mode.name}&code=${Uri.encodeComponent(_codeWord)}&resume=1',
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(app.tr('Continue run', 'کھیل جاری رکھیں')),
                  ),
                  TextButton(
                    onPressed: () async {
                      await app.clearSimulatorCheckpoint();
                      if (context.mounted) _start(context);
                    },
                    child: Text(app.tr('Start over', 'دوبارہ شروع کریں')),
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: () => _start(context),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      app.tr('Start Safe Route', 'محفوظ راستہ شروع کریں'),
                    ),
                  ),
                TextButton.icon(
                  onPressed: () => _showSimHelp(context, ur),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(app.tr('Get help', 'مدد لیں')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    context.go(
      '/sim/s3/play?mode=${_mode.name}&code=${Uri.encodeComponent(_codeWord)}',
    );
  }
}

class SimPlayScreen extends StatefulWidget {
  const SimPlayScreen({super.key});

  @override
  State<SimPlayScreen> createState() => _SimPlayScreenState();
}

class SafeRoutePreview extends StatelessWidget {
  const SafeRoutePreview({super.key, this.height = 120, this.asset});
  final double height;
  final String? asset;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        asset ?? 'assets/scenarios/s3/s3_intro.jpg',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const CustomPaint(painter: _SafeRouteWorldPainter()),
      ),
    ),
  );
}

class _SimPlayScreenState extends State<SimPlayScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  SimController? _controller;
  Ticker? _ticker;
  Duration? _lastElapsed;
  bool _shoutHeld = false;
  bool _manualPause = false;
  double _lastSavedClock = -10;
  String _lastSavedPosition = '';
  bool _resultStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final app = context.read<AppState>();
    final route = GoRouterState.of(context);
    final mode = route.uri.queryParameters['mode'] == 'relaxed'
        ? SimMode.relaxed
        : SimMode.realTime;
    final code = route.uri.queryParameters['code'] ?? 'Mango Rocket';
    final resume = route.uri.queryParameters['resume'] == '1'
        ? SimState.resumeFromCheckpoint(app.simulatorCheckpoint ?? const {})
        : null;
    _controller = SimController(
      content: safeRouteContent,
      profile: {
        'isUrdu': app.isUrdu,
        'childName': app.childName,
        'isPremium': app.isPremium,
        'streak': app.streak,
        'bestScores': app.bestScores,
        'codeWord': code,
      },
      mode: mode,
      age: app.childAge,
      resume: resume,
    )..addListener(_onControllerChanged);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      controller.pause();
    } else if (state == AppLifecycleState.resumed && _manualPause == false) {
      controller.resume();
    }
  }

  void _onTick(Duration elapsed) {
    final previous = _lastElapsed;
    _lastElapsed = elapsed;
    if (previous != null) {
      final dt = (elapsed - previous).inMicroseconds / 1000000;
      final controller = _controller;
      if (controller != null) {
        controller.tick(dt);
        if (_shoutHeld) controller.holdShout(dt, holding: true);
      }
    }
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final position = '${controller.s.nodeId}:${controller.s.lineIndex}';
    if (position != _lastSavedPosition ||
        controller.s.clock - _lastSavedClock >= 4) {
      _lastSavedPosition = position;
      _lastSavedClock = controller.s.clock;
      unawaited(
        context.read<AppState>().saveSimulatorCheckpoint(
          controller.checkpoint(),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_onControllerChanged);
    _controller?.dispose();
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return ChangeNotifierProvider<SimController>.value(
      value: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final node = controller.currentNode;
          final s = controller.s;
          final index = s.lineIndex
              .clamp(0, math.max(0, node.lines.length - 1))
              .toInt();
          final line = node.lines.isEmpty ? null : node.lines[index];
          final ur = app.isUrdu;
          final lineText = line?.text
              .get(ur)
              .replaceAll('{childName}', app.childName)
              .replaceAll('{codeWord}', _localizedCodeWord(s.codeWord, ur))
              .replaceAll('{carColour}', s.traits.carColour.get(ur));
          final reduceMotion = reduceMotionOf(context);
          return Scaffold(
            backgroundColor: _simCream,
            body: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final panelHeight = math
                    .min(
                      constraints.maxHeight,
                      math.min(
                        560.0,
                        math.max(320.0, constraints.maxHeight * .58),
                      ),
                    )
                    .toDouble();
                final panelWidth = wide
                    ? math.min(720.0, constraints.maxWidth - 32).toDouble()
                    : constraints.maxWidth;
                final stage = _WorldStage(
                  app: app,
                  controller: controller,
                  state: s,
                  ur: ur,
                  reduceMotion: reduceMotion,
                  panelHeight: panelHeight,
                  onPause: () {
                    _manualPause = true;
                    unawaited(
                      _showPauseMenu(
                        context,
                        controller,
                        app,
                        onClosed: () => _manualPause = false,
                      ),
                    );
                  },
                  onHelp: () => _showSimHelp(context, ur),
                  onFlag: line?.redFlagId == null
                      ? null
                      : () => controller.spotFlag(index),
                );
                return Stack(
                  key: const ValueKey('s3-fullscreen-stage'),
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(child: stage),
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: 0,
                      height: panelHeight,
                      child: Center(
                        child: SizedBox(
                          width: panelWidth,
                          height: panelHeight,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _simCream.withValues(alpha: .97),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x440B1A2E),
                                    blurRadius: 28,
                                    offset: Offset(0, -8),
                                  ),
                                ],
                              ),
                              child: SafeArea(
                                top: false,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: 9,
                                        bottom: 3,
                                      ),
                                      child: Container(
                                        width: 42,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFB7B6AD),
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                      ),
                                    ),
                                    _ActionBar(controller: controller, ur: ur),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          10,
                                          0,
                                          10,
                                          8,
                                        ),
                                        child: _DecisionPanel(
                                          app: app,
                                          controller: controller,
                                          line: line,
                                          lineText: lineText,
                                          reduceMotion: reduceMotion,
                                          onFinish: () =>
                                              _finish(context, controller, app),
                                          onHelp: () =>
                                              _showSimHelp(context, ur),
                                          onShoutStart: () =>
                                              setState(() => _shoutHeld = true),
                                          onShoutEnd: () {
                                            _shoutHeld = false;
                                            controller.holdShout(
                                              0,
                                              holding: false,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _finish(
    BuildContext context,
    SimController controller,
    AppState app,
  ) async {
    if (_resultStarted) return;
    _resultStarted = true;
    controller.pause();
    final result = controller.finish();
    final completionId =
        '${controller.s.seed}:${controller.s.clock.toStringAsFixed(2)}:${controller.s.timeline.length}';
    final rewards = await app.recordSimulatorResult(
      id: 's3',
      score: result.score,
      dimensionScores: result.dimensionScores,
      badges: result.badges,
      quickStars: controller.s.quickStars,
      completionId: completionId,
    );
    final payload = {
      'score': result.score,
      'dimensionScores': result.dimensionScores,
      'eventScores': result.eventScores,
      'badges': result.badges.toList(),
      'tier': result.tier,
      'coins': rewards.coins,
      'route': result.route,
      'quickStars': controller.s.quickStars,
      'flagsShown': controller.s.flagsShown.toList(),
      'flagsSpotted': controller.s.flagsSpotted.toList(),
      'timeline': controller.s.timeline.map((item) => item.toJson()).toList(),
      'seed': controller.s.seed,
    };
    app.lastSimulatorResult = payload;
    await app.saveLastSimulatorResult(payload);
    if (context.mounted) context.go('/sim/s3/result');
  }
}

class _SimTopBar extends StatelessWidget {
  const _SimTopBar({
    required this.app,
    required this.controller,
    required this.onPause,
    required this.onHelp,
    required this.onFlag,
  });

  final AppState app;
  final SimController controller;
  final VoidCallback onPause;
  final VoidCallback onHelp;
  final VoidCallback? onFlag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .38),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: app.tr('Pause and exit safely', 'محفوظ طریقے سے روکیں'),
            onPressed: onPause,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: .25),
              foregroundColor: Colors.white,
              minimumSize: const Size(44, 44),
            ),
            icon: const Icon(Icons.pause_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              controller.s.nodeId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withValues(alpha: .8),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              app.tr('DEMO · SIMULATED', 'ڈیمو · فرضی مشق'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (onFlag != null)
            IconButton(
              tooltip: app.tr('Spot this clue', 'اس اشارے کو پہچانیں'),
              onPressed: onFlag,
              style: IconButton.styleFrom(
                foregroundColor: const Color(0xFFFFB8A7),
                minimumSize: const Size(42, 42),
              ),
              icon: const Icon(Icons.flag_rounded),
            ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: app.tr('Help', 'مدد'),
            onPressed: onHelp,
            style: IconButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(42, 42),
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
    );
  }
}

class _SimHud extends StatelessWidget {
  const _SimHud({
    required this.state,
    required this.ur,
    required this.reduceMotion,
  });

  final SimState state;
  final bool ur;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: .52),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: .18)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Meter(
          label: ur ? 'فاصلہ' : 'Distance',
          value: state.distance / 12,
          trailing: '${state.distance.toStringAsFixed(1)} m',
          color: const Color(0xFFFFB960),
          reduceMotion: reduceMotion,
          onDark: true,
        ),
        Row(
          children: [
            Expanded(
              child: _Meter(
                label: ur ? 'دباؤ' : 'Pressure',
                value: state.pressure / 100,
                color: const Color(0xFFFFD16C),
                reduceMotion: reduceMotion,
                onDark: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Meter(
                label: ur ? 'حوصلہ' : 'Brave',
                value: state.brave / 100,
                color: const Color(0xFF66A891),
                reduceMotion: reduceMotion,
                onDark: true,
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 6,
            children: [
              _HudBadge(
                icon: Icons.flag_rounded,
                label: ur
                    ? 'اشارے ${state.flagsSpotted.length}/${state.flagsShown.length}'
                    : 'Flags ${state.flagsSpotted.length}/${state.flagsShown.length}',
              ),
              _HudBadge(
                icon: Icons.groups_rounded,
                label: ur
                    ? 'لوگ ${state.peopleNearby}'
                    : 'People ${state.peopleNearby}',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HudBadge extends StatelessWidget {
  const _HudBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _Meter extends StatelessWidget {
  const _Meter({
    required this.label,
    required this.value,
    required this.color,
    required this.reduceMotion,
    this.onDark = false,
    this.trailing,
  });

  final String label;
  final double value;
  final Color color;
  final bool reduceMotion;
  final bool onDark;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: onDark ? Colors.white : null,
              fontWeight: onDark ? FontWeight.w800 : null,
            ),
          ),
        ),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value.clamp(0, 1)),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            builder: (context, amount, _) => ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: amount,
                minHeight: 8,
                color: color,
                backgroundColor: onDark
                    ? Colors.white.withValues(alpha: .3)
                    : const Color(0xFFE9E9E5),
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: TextStyle(
              color: onDark ? Colors.white : null,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ],
    ),
  );
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.controller, required this.ur});

  final SimController controller;
  final bool ur;

  @override
  Widget build(BuildContext context) {
    final actions = controller.availableActions;
    if (actions.isEmpty) return const SizedBox(height: 4);
    return SizedBox(
      height: 62,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final action = actions[index];
          return ActionChip(
            avatar: Icon(action.icon, size: 18),
            label: Text(action.label.get(ur)),
            onPressed: () => controller.act(action.id),
          );
        },
      ),
    );
  }
}

IconData _choiceIconFor(String id) => switch (id) {
  'stepBack' || 'back' || 'leave' => Icons.directions_walk_rounded,
  'sayNo' || 'refuse_call' || 'quiet' => Icons.front_hand_rounded,
  'walkToGuard' || 'guardBooth' || 'help' => Icons.shield_rounded,
  'callAbbu' || 'call' || 'keep' => Icons.call_rounded,
  'askCodeWord' || 'code' || 'guess' => Icons.key_rounded,
  'car' || 'go' => Icons.directions_car_rounded,
  'shop' || 'tell' => Icons.storefront_rounded,
  'gate' || 'tree' || 'roadside' || 'alley' || 'home' => Icons.place_rounded,
  'shout' => Icons.campaign_rounded,
  'proof' || 'specific' || 'report' => Icons.fact_check_rounded,
  'safe' || 'wait' => Icons.people_alt_rounded,
  _ => Icons.lightbulb_rounded,
};

class _DecisionPanel extends StatelessWidget {
  const _DecisionPanel({
    required this.app,
    required this.controller,
    required this.line,
    required this.lineText,
    required this.reduceMotion,
    required this.onFinish,
    required this.onHelp,
    required this.onShoutStart,
    required this.onShoutEnd,
  });

  final AppState app;
  final SimController controller;
  final SimLine? line;
  final String? lineText;
  final bool reduceMotion;
  final VoidCallback onFinish;
  final VoidCallback onHelp;
  final VoidCallback onShoutStart;
  final VoidCallback onShoutEnd;

  @override
  Widget build(BuildContext context) {
    final ur = app.isUrdu;
    final node = controller.currentNode;
    final s = controller.s;
    final canShowLine =
        line != null &&
        (node.id == 'N01' ||
            controller.waitingForInput == false ||
            s.lineIndex < node.lines.length);
    final showOptions = controller.waitingForInput && node.options.isNotEmpty;
    final isTerminal = node.id == 'N14';
    final prompt = node.prompt?.get(ur);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (controller.feedback != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: _simTeal),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.feedback!.get(ur),
                        style: const TextStyle(
                          color: _simNavy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (node.id == 'N10')
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    _BreathingGuide(reduceMotion: reduceMotion),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        app.tr(
                          'Take a slow breath with Dost.',
                          'دوست کے ساتھ آہستہ سانس لیں۔',
                        ),
                        style: const TextStyle(
                          color: _simNavy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (node.id == 'N08B')
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SnapshotNote(state: s, ur: ur),
              ),
            if (controller.frozen)
              _FreezeCard(controller: controller, ur: ur)
            else if (node.id == 'N11')
              _RecallBoard(controller: controller, ur: ur)
            else if (node.id == 'N07b')
              _ShoutButton(
                controller: controller,
                ur: ur,
                lineText: lineText,
                canShout: controller.waitingForInput,
                onContinue: controller.continueBeat,
                onStart: onShoutStart,
                onEnd: onShoutEnd,
              )
            else ...[
              if (canShowLine && lineText != null) ...[
                Row(
                  children: [
                    _SpeakerChip(speaker: line!.speaker, ur: ur),
                    const Spacer(),
                    if (controller.decisionTimed)
                      _TimerPill(
                        remaining: controller.decisionTimeRemaining,
                        total: controller.decisionTimeLimit,
                        ur: ur,
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  lineText!,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (prompt != null && (!canShowLine || showOptions)) ...[
                const SizedBox(height: 6),
                Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
              if (showOptions) ...[
                const SizedBox(height: 12),
                for (final option in node.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: FilledButton.tonal(
                      onPressed: s.disabledOptions.contains(option.id)
                          ? null
                          : () => controller.choose(option.id),
                      style: FilledButton.styleFrom(
                        alignment: AlignmentDirectional.centerStart,
                        minimumSize: const Size.fromHeight(76),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: _simNavy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: const BorderSide(color: Color(0xFFE8E8DF)),
                        ),
                        elevation: 1,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F4EC),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              _choiceIconFor(option.id),
                              color: _simTeal,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.text.get(ur),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: _simTeal,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (controller.frozen == false &&
                  controller.mode == SimMode.relaxed &&
                  !controller.waitingForInput &&
                  node.lines.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    onPressed: controller.continueBeat,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(app.tr('Continue', 'جاری رکھیں')),
                  ),
                ),
              if (node.id == 'N08B' ||
                  node.id == 'N10' ||
                  (node.kind == SimNodeKind.scene && !showOptions))
                FilledButton.tonalIcon(
                  onPressed: controller.continueBeat,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(app.tr('Continue', 'جاری رکھیں')),
                ),
              if (isTerminal)
                FilledButton.icon(
                  onPressed: onFinish,
                  icon: const Icon(Icons.emoji_events_rounded),
                  label: Text(
                    app.tr('Finish safe route', 'محفوظ راستہ مکمل کریں'),
                  ),
                ),
            ],
            if (controller.freezeHint != null && controller.frozen == false)
              Text(controller.freezeHint!.get(ur)),
            TextButton(
              onPressed: onHelp,
              child: Text(app.tr('Help is always here', 'مدد ہمیشہ دستیاب ہے')),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakerChip extends StatelessWidget {
  const _SpeakerChip({required this.speaker, required this.ur});
  final SimSpeaker speaker;
  final bool ur;

  @override
  Widget build(BuildContext context) {
    final title = switch (speaker) {
      SimSpeaker.story => ur ? 'کہانی' : 'Story',
      SimSpeaker.dost => 'Dost',
      SimSpeaker.child => ur ? 'آپ' : 'You',
      SimSpeaker.kareem => ur ? 'مہمان' : 'Visitor',
      SimSpeaker.guard => ur ? 'گارڈ' : 'Guard',
      SimSpeaker.shopkeeper => ur ? 'دکاندار' : 'Shopkeeper',
      SimSpeaker.abbu => ur ? 'ابو' : 'Abbu',
    };
    return Chip(
      avatar: Icon(
        speaker == SimSpeaker.dost
            ? Icons.favorite_rounded
            : Icons.chat_bubble_rounded,
        size: 16,
      ),
      label: Text(title),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({
    required this.remaining,
    required this.total,
    required this.ur,
  });
  final double remaining;
  final double total;
  final bool ur;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          value: total <= 0 ? 0 : (remaining / total).clamp(0, 1),
          strokeWidth: 3,
          color: _simTeal,
        ),
      ),
      const SizedBox(width: 6),
      Text(
        '${remaining.ceil()}s',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ],
  );
}

class _FreezeCard extends StatelessWidget {
  const _FreezeCard({required this.controller, required this.ur});
  final SimController controller;
  final bool ur;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        controller.freezeReason ?? (ur ? 'رکیں اور سوچیں' : 'Pause and think'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      if (controller.freezeHint != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(controller.freezeHint!.get(ur)),
        ),
      if (controller.freezeConsequence != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(controller.freezeConsequence!.get(ur)),
        ),
      if (controller.freezeCoaching != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(controller.freezeCoaching!.get(ur)),
        ),
      const SizedBox(height: 8),
      FilledButton.tonalIcon(
        onPressed: controller.rewind,
        icon: const Icon(Icons.replay_rounded),
        label: Text(ur ? 'دوبارہ کوشش' : 'Try again'),
      ),
    ],
  );
}

class _ShoutButton extends StatelessWidget {
  const _ShoutButton({
    required this.controller,
    required this.ur,
    required this.lineText,
    required this.canShout,
    required this.onContinue,
    required this.onStart,
    required this.onEnd,
  });
  final SimController controller;
  final bool ur;
  final String? lineText;
  final bool canShout;
  final VoidCallback onContinue;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final relaxed = controller.mode == SimMode.relaxed;
    return Column(
      children: [
        if (lineText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(lineText!, textAlign: TextAlign.center),
          ),
        if (controller.mode == SimMode.relaxed &&
            !controller.waitingForInput &&
            controller.currentNode.lines.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onContinue,
              child: Text(ur ? 'جاری رکھیں' : 'Continue'),
            ),
          ),
        Text(
          ur
              ? 'واضح اور پُراعتماد آواز میں بولیں'
              : 'Use a clear, confident voice',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: !canShout || !relaxed ? null : controller.tapShout,
          onLongPressStart: !canShout || relaxed ? null : (_) => onStart(),
          onLongPressEnd: !canShout || relaxed ? null : (_) => onEnd(),
          onLongPressCancel: !canShout || relaxed ? null : onEnd,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE6A7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.record_voice_over_rounded,
                  size: 30,
                  color: _simNavy,
                ),
                Text(
                  relaxed
                      ? (ur
                            ? 'تین بار ٹیپ کریں (${controller.relaxedShoutTaps}/3)'
                            : 'Tap three times (${controller.relaxedShoutTaps}/3)')
                      : (ur ? 'دبا کر رکھیں' : 'Press and hold'),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                if (!relaxed)
                  LinearProgressIndicator(
                    value: (controller.shoutHoldProgress / 1.8).clamp(0, 1),
                    color: _simTeal,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecallBoard extends StatefulWidget {
  const _RecallBoard({required this.controller, required this.ur});
  final SimController controller;
  final bool ur;

  @override
  State<_RecallBoard> createState() => _RecallBoardState();
}

class _RecallBoardState extends State<_RecallBoard> {
  final Map<int, String> _selected = {};
  final _labels = const [
    ('Shirt', 'قمیض'),
    ('Headwear', 'سر کی چیز'),
    ('Car colour', 'گاڑی کا رنگ'),
    ('Car detail', 'گاڑی کی نشانی'),
    ('First words', 'پہلے الفاظ'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.ur
            ? 'آپ کو کون سی تفصیلات یاد ہیں؟'
            : 'What details do you remember?',
        style: const TextStyle(fontWeight: FontWeight.w900),
      ),
      for (var row = 0; row < 5; row++)
        DropdownButtonFormField<String>(
          initialValue: _selected[row],
          decoration: InputDecoration(
            labelText: widget.ur ? _labels[row].$2 : _labels[row].$1,
            isDense: true,
          ),
          items: [
            for (final option in widget.controller.recallOptionsForRow(row))
              DropdownMenuItem(
                value: option,
                child: Text(
                  option,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;
            _selected[row] = value;
            widget.controller.setRecall(row, value);
            setState(() {});
          },
        ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _selected.length == 5
            ? widget.controller.submitRecall
            : null,
        child: Text(widget.ur ? 'جمع کریں' : 'Submit details'),
      ),
    ],
  );
}

String _sceneAssetForState(SimState state) {
  switch (state.nodeId) {
    case 'N01':
      return 'assets/scenarios/s3/s3_intro.jpg';
    case 'N03':
      if (state.lineIndex <= 1) {
        return 'assets/scenarios/s3/s3_approach.jpg';
      }
      if (state.lineIndex <= 3) {
        return 'assets/scenarios/s3/s3_warning_signs.jpg';
      }
      if (state.lineIndex <= 6) {
        return 'assets/scenarios/s3/s3_urgency_excuse.jpg';
      }
      return 'assets/scenarios/s3/s3_pressure.jpg';
    case 'N03B':
    case 'N07a':
    case 'N07b':
    case 'N08':
    case 'N08B':
      return 'assets/scenarios/s3/s3_escape_to_people.jpg';
    case 'N04':
    case 'N06':
      return 'assets/scenarios/s3/s3_pressure.jpg';
    case 'N04B':
      return 'assets/scenarios/s3/s3_warning_signs.jpg';
    case 'N05':
      return 'assets/scenarios/s3/s3_confirm_call.jpg';
    case 'N05B':
      return 'assets/scenarios/s3/s3_parent_confirmed.jpg';
    case 'N09':
    case 'N10':
      return 'assets/scenarios/s3/s3_safe_shop.jpg';
    case 'N11':
      return 'assets/scenarios/s3/s3_describe.jpg';
    case 'N12':
      return 'assets/scenarios/s3/s3_report.jpg';
    case 'N14':
      return 'assets/scenarios/s3/s3_final.jpg';
    default:
      return 'assets/scenarios/s3/s3_intro.jpg';
  }
}

class _WorldStage extends StatelessWidget {
  const _WorldStage({
    required this.app,
    required this.controller,
    required this.state,
    required this.ur,
    required this.reduceMotion,
    required this.panelHeight,
    required this.onPause,
    required this.onHelp,
    required this.onFlag,
  });

  final AppState app;
  final SimController controller;
  final SimState state;
  final bool ur;
  final bool reduceMotion;
  final double panelHeight;
  final VoidCallback onPause;
  final VoidCallback onHelp;
  final VoidCallback? onFlag;

  @override
  Widget build(BuildContext context) {
    final background = _sceneAssetForState(state);
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 520),
            layoutBuilder: (currentChild, previousChildren) => Stack(
              fit: StackFit.expand,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            ),
            child: SizedBox.expand(
              key: ValueKey(background),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1.06, end: 1),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(seconds: 8),
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Image.asset(
                  background,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  errorBuilder: (context, error, stackTrace) => CustomPaint(
                    painter: _SafeRouteWorldPainter(
                      state: state,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x22000000),
                    Colors.transparent,
                    Color(0x33000000),
                  ],
                  stops: [0, .45, 1],
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: 10,
          end: 10,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: _SimTopBar(
              app: app,
              controller: controller,
              onPause: onPause,
              onHelp: onHelp,
              onFlag: onFlag,
            ),
          ),
        ),
        PositionedDirectional(
          start: 12,
          end: 12,
          bottom: panelHeight + 8,
          child: _SimHud(state: state, ur: ur, reduceMotion: reduceMotion),
        ),
      ],
    );
  }
}

class _BreathingGuide extends StatefulWidget {
  const _BreathingGuide({required this.reduceMotion});
  final bool reduceMotion;

  @override
  State<_BreathingGuide> createState() => _BreathingGuideState();
}

class _BreathingGuideState extends State<_BreathingGuide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _breath.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _BreathingGuide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _breath.stop();
      _breath.value = .5;
    } else if (oldWidget.reduceMotion) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _breath,
    builder: (context, child) => Transform.scale(
      scale: widget.reduceMotion ? .94 : .88 + _breath.value * .14,
      child: child,
    ),
    child: Container(
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFE0F4EC).withValues(alpha: .92),
        border: Border.all(color: _simTeal, width: 3),
      ),
      child: const Icon(Icons.air_rounded, color: _simTeal, size: 36),
    ),
  );
}

class _SnapshotNote extends StatelessWidget {
  const _SnapshotNote({required this.state, required this.ur});
  final SimState state;
  final bool ur;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(9),
      child: Text(
        ur
            ? '${state.traits.shirt.get(true)} · ${state.traits.headwear.get(true)} · '
                  '${state.traits.carColour.get(true)} گاڑی · ${state.traits.carMark.get(true)}'
            : '${state.traits.shirt.en} · ${state.traits.headwear.en} · '
                  '${state.traits.carColour.en} car · ${state.traits.carMark.en}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _SafeRouteWorldPainter extends CustomPainter {
  const _SafeRouteWorldPainter({this.state, this.reduceMotion = true});

  final SimState? state;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 390;
    canvas.save();
    canvas.scale(scale, size.height / 220);
    final w = 390.0;
    final h = 220.0;
    final paint = Paint()..isAntiAlias = true;
    paint.shader = const LinearGradient(
      colors: [Color(0xFFFFE5B5), Color(0xFFFFF9EF)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 390, 220), paint);
    paint.shader = null;
    for (var i = 0; i < 6; i++) {
      paint.color = [
        const Color(0xFFE5D3C5),
        const Color(0xFFD9E2D9),
        const Color(0xFFE8D9B7),
      ][i % 3];
      final x = i * 73.0 - 20;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 42, 62, 92 + (i % 2) * 18),
          const Radius.circular(7),
        ),
        paint,
      );
      paint.color = const Color(0xFFFFF4D6);
      for (var row = 0; row < 2; row++) {
        canvas.drawRect(Rect.fromLTWH(x + 11, 55 + row * 22, 10, 12), paint);
        canvas.drawRect(Rect.fromLTWH(x + 39, 55 + row * 22, 10, 12), paint);
      }
    }
    paint.color = const Color(0xFFB88C58);
    canvas.drawRect(const Rect.fromLTWH(70, 99, 242, 64), paint);
    paint.color = const Color(0xFFFFD66E);
    canvas.drawRect(const Rect.fromLTWH(76, 91, 230, 15), paint);
    for (var i = 0; i < 6; i++) {
      paint.color = i.isEven
          ? const Color(0xFFFFF2CF)
          : const Color(0xFFF2B74D);
      canvas.drawRect(Rect.fromLTWH(76 + i * 38.3, 91, 19.2, 15), paint);
    }
    paint.color = const Color(0xFF3B7A70);
    _drawCentered(
      canvas,
      'GENERAL STORE',
      const Offset(187, 119),
      9,
      Colors.white,
    );

    paint.color = const Color(0xFFDFB77A);
    canvas.drawRect(const Rect.fromLTWH(270, 75, 120, 55), paint);
    paint.color = const Color(0xFF6D9A83);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(275, 48, 108, 48),
        const Radius.circular(50),
      ),
      paint,
    );
    paint.color = const Color(0xFFFFF9E8);
    _drawCentered(canvas, 'SCHOOL', const Offset(329, 112), 11, _simNavy);
    paint.color = const Color(0xFF738A87);
    canvas.drawRect(const Rect.fromLTWH(20, 160, 370, 60), paint);
    paint.color = const Color(0xFFEFE6CF);
    for (var x = 26; x < 385; x += 48) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x.toDouble(), 188, 24, 4),
          const Radius.circular(3),
        ),
        paint,
      );
    }
    paint.color = const Color(0xFF477E6C);
    canvas.drawRect(const Rect.fromLTWH(326, 132, 30, 28), paint);
    paint.color = const Color(0xFFE9C874);
    canvas.drawCircle(const Offset(341, 144), 10, paint);

    final showVisitor =
        state != null &&
        (state!.nodeId.startsWith('N03') ||
            state!.nodeId.startsWith('N04') ||
            state!.nodeId.startsWith('N05') ||
            state!.nodeId.startsWith('N06') ||
            state!.nodeId.startsWith('N07') ||
            state!.nodeId == 'N08' ||
            state!.nodeId == 'N08B');
    final kidX = state?.route == 'guardEarly' ? 332.0 : 305.0;
    _drawPerson(
      canvas,
      Offset(kidX, 185),
      const Color(0xFF2C8F86),
      child: true,
    );
    _drawPerson(canvas, const Offset(343, 174), const Color(0xFF416C8C));
    if (showVisitor) {
      final carX = math.max(195.0, kidX - state!.distance * 6 - 24);
      _drawPerson(
        canvas,
        Offset(math.max(210.0, kidX - (state!.distance * 6)), 178),
        const Color(0xFF8A765F),
      );
      paint.color = _carPaint(state!);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(carX, 177, 42, 18),
          const Radius.circular(7),
        ),
        paint,
      );
      paint.color = const Color(0xFF354D65);
      canvas.drawCircle(Offset(carX + 9, 196), 5, paint);
      canvas.drawCircle(Offset(carX + 33, 196), 5, paint);
      paint.color = const Color(0xFFFFD66E);
      if (state!.traits.carMark.en.startsWith('a yellow')) {
        canvas.drawCircle(Offset(carX + 31, 181), 3, paint);
      } else if (state!.traits.carMark.en.startsWith('a dent')) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawArc(
          Rect.fromLTWH(carX + 15, 178, 9, 7),
          0,
          math.pi,
          false,
          paint,
        );
        paint.style = PaintingStyle.fill;
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(carX + 18, 176, 8, 6),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
    paint.color = const Color(0xFF16877F);
    canvas.drawCircle(const Offset(35, 33), 19, paint);
    paint.color = Colors.white;
    canvas.drawCircle(const Offset(30, 30), 3, paint);
    canvas.drawCircle(const Offset(40, 30), 3, paint);
    paint
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawArc(const Rect.fromLTWH(28, 33, 14, 9), .1, 2.8, false, paint);
    paint.style = PaintingStyle.fill;
    canvas.restore();
  }

  Color _carPaint(SimState state) {
    if (state.traits.carColour.en == 'silver') return const Color(0xFFC7D0D4);
    if (state.traits.carColour.en == 'white') return const Color(0xFFF7F5E9);
    return const Color(0xFF718BA7);
  }

  void _drawPerson(
    Canvas canvas,
    Offset feet,
    Color top, {
    bool child = false,
  }) {
    final p = Paint()..isAntiAlias = true;
    final scale = child ? .72 : 1.0;
    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    canvas.scale(scale);
    p.color = const Color(0xFF32435A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -18, 7, 18),
        const Radius.circular(4),
      ),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, -18, 7, 18),
        const Radius.circular(4),
      ),
      p,
    );
    p.color = top;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -56, 30, 38),
        const Radius.circular(10),
      ),
      p,
    );
    p.color = const Color(0xFFE8B68D);
    canvas.drawCircle(const Offset(0, -66), 13, p);
    p.color = const Color(0xFF34445B);
    canvas.drawArc(
      const Rect.fromLTWH(-13, -79, 26, 18),
      math.pi,
      math.pi,
      false,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    p.style = PaintingStyle.fill;
    p.color = const Color(0xFF263B51);
    canvas.drawCircle(const Offset(-4, -67), 1.4, p);
    canvas.drawCircle(const Offset(4, -67), 1.4, p);
    canvas.restore();
  }

  void _drawCentered(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _SafeRouteWorldPainter oldDelegate) {
    // The painter reads mutable simulator state, so both delegates share it.
    return true;
  }
}

class SimResultScreen extends StatelessWidget {
  const SimResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final result = app.lastSimulatorResult;
    final ur = app.isUrdu;
    if (result == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/sim/s3'),
            child: Text(
              app.tr('Start a Safe Route run', 'محفوظ راستہ شروع کریں'),
            ),
          ),
        ),
      );
    }
    final score = result['score'] as int? ?? 0;
    final dimensions = Map<String, int>.from(
      result['dimensionScores'] as Map? ?? {},
    );
    final badges = (result['badges'] as List? ?? const []).cast<String>();
    final timeline = (result['timeline'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final shown = (result['flagsShown'] as List? ?? const []).cast<String>();
    final spotted = (result['flagsSpotted'] as List? ?? const [])
        .cast<String>();
    return Scaffold(
      backgroundColor: _simCream,
      appBar: AppBar(
        backgroundColor: _simCream,
        title: Text(app.tr('Safe Route complete', 'محفوظ راستہ مکمل')),
        leading: IconButton(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.home_rounded),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            SoftCard(
              color: const Color(0xFFE6F4ED),
              child: Column(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 52,
                    color: Color(0xFFC39134),
                  ),
                  Text(
                    result['tier']?.toString() ?? safeRouteTier(score),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    app.tr(
                      'You practised a safe route. Every choice is a chance to learn.',
                      'آپ نے محفوظ راستے کی مشق کی۔ ہر انتخاب سیکھنے کا موقع ہے۔',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 116,
                    height: 116,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: score / 100,
                          strokeWidth: 10,
                          backgroundColor: const Color(0xFFDCE9E1),
                          color: _simTeal,
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$score',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              app.tr('Practice score', 'مشق اسکور'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.tr('Your route', 'آپ کا راستہ'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final entry in timeline)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  backgroundColor: const Color(0xFFE2F1EA),
                                  child: Icon(
                                    _routeIcon(
                                      entry['nodeId']?.toString() ?? '',
                                    ),
                                    color: _simTeal,
                                  ),
                                ),
                                Text(
                                  entry['nodeId']?.toString() ?? '',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    app.tr(
                      'Safe place: ${result['route'] ?? 'shop'}',
                      'محفوظ جگہ: دکان',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.tr('Clues noticed', 'پہچانے گئے اشارے'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (shown.isEmpty)
                    Text(
                      app.tr(
                        'Dost will help you practise spotting clues next time.',
                        'دوست اگلی بار اشارے پہچاننے میں مدد کرے گا۔',
                      ),
                    ),
                  for (final flag in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Chip(
                        avatar: Icon(
                          spotted.contains(flag)
                              ? Icons.check_circle_rounded
                              : Icons.lightbulb_outline_rounded,
                          color: spotted.contains(flag)
                              ? _simTeal
                              : Colors.blueGrey,
                        ),
                        label: Text(_flagName(flag, ur)),
                        backgroundColor: spotted.contains(flag)
                            ? const Color(0xFFE4F4ED)
                            : const Color(0xFFECEDEB),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.tr('Practice areas', 'مشق کے پہلو'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final dimension in const [
                    'safety',
                    'resilience',
                    'social',
                    'communication',
                    'emotional',
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 115,
                            child: Text(_dimensionName(dimension, ur)),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (dimensions[dimension] ?? 0) / 100,
                              minHeight: 8,
                              color: _simTeal,
                              backgroundColor: const Color(0xFFE8E8E2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${dimensions[dimension] ?? 0}%'),
                        ],
                      ),
                    ),
                  if (!app.isPremium)
                    TextButton(
                      onPressed: () => context.push('/paywall'),
                      child: Text(
                        app.tr('Unlock full breakdown', 'مکمل تفصیل کھولیں'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              color: const Color(0xFFFFF0D2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.tr('Rewards', 'انعامات'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    app.tr(
                      '${result['coins'] ?? 0} coins earned',
                      '${result['coins'] ?? 0} سکے حاصل ہوئے',
                    ),
                  ),
                  if ((result['quickStars'] as int? ?? 0) > 0)
                    Text(
                      app.tr(
                        '${result['quickStars']} quick stars',
                        '${result['quickStars']} فوری ستارے',
                      ),
                    ),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: badges
                          .map(
                            (badge) => Chip(
                              avatar: const Icon(Icons.military_tech_rounded),
                              label: Text(badge),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () async {
                await app.clearSimulatorCheckpoint();
                if (context.mounted) context.go('/sim/s3');
              },
              icon: const Icon(Icons.replay_rounded),
              label: Text(app.tr('Play again', 'دوبارہ کھیلیں')),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.home_rounded),
              label: Text(app.tr('Home', 'ہوم')),
            ),
            TextButton(
              onPressed: () => context.go('/intro/s3'),
              child: Text(
                app.tr('Play the story version', 'کہانی والا کھیل کھیلیں'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _routeIcon(String id) {
    if (id == 'N01' || id.startsWith('N03')) return Icons.school_rounded;
    if (id.startsWith('N04') || id.startsWith('N06')) return Icons.flag_rounded;
    if (id.startsWith('N05')) return Icons.phone_rounded;
    if (id.startsWith('N07') || id == 'N08') {
      return Icons.directions_run_rounded;
    }
    if (id == 'N09') return Icons.storefront_rounded;
    if (id == 'N11') return Icons.menu_book_rounded;
    return Icons.check_circle_rounded;
  }

  String _flagName(String id, bool ur) => switch (id) {
    'knowsName' => ur ? 'نام جاننا شناخت نہیں' : 'Knowing my name is not proof',
    'emergencyStory' => ur ? 'جلدی کی کہانی' : 'A rushed emergency story',
    'familyDetails' => ur ? 'گھر کی تفصیلات' : 'Details about my family',
    'hurryToCar' => ur ? 'گاڑی کی طرف جلدی' : 'Hurrying me to a car',
    'treat' => ur ? 'تحفے کا اشارہ' : 'An unexpected treat',
    'skipTeacher' => ur ? 'استاد کو چھوڑنا' : 'Skipping the teacher',
    _ => id,
  };

  String _dimensionName(String id, bool ur) => switch (id) {
    'safety' => ur ? 'حفاظت' : 'Safety',
    'resilience' => ur ? 'حوصلہ' : 'Resilience',
    'social' => ur ? 'مددگار لوگ' : 'Trusted people',
    'communication' => ur ? 'بات چیت' : 'Communication',
    _ => ur ? 'جذبات' : 'Emotional skills',
  };
}

Future<void> _showPauseMenu(
  BuildContext context,
  SimController controller,
  AppState app, {
  required VoidCallback onClosed,
}) async {
  controller.pause();
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              app.tr('Pause and take a breath', 'رکیں اور سکون سے سانس لیں'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, 'resume'),
              child: Text(app.tr('Resume', 'جاری رکھیں')),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(sheetContext, 'help'),
              child: Text(app.tr('Get help', 'مدد لیں')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheetContext, 'exit'),
              child: Text(
                app.tr('Save and exit to briefing', 'محفوظ کر کے باہر جائیں'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  onClosed();
  if (!context.mounted) return;
  if (action == 'resume') {
    controller.resume();
  } else if (action == 'help') {
    await _showSimHelp(context, app.isUrdu);
    if (context.mounted) controller.resume();
  } else if (action == 'exit') {
    await app.saveSimulatorCheckpoint(controller.checkpoint());
    if (context.mounted) context.go('/sim/s3');
  }
}

Future<void> _showSimHelp(
  BuildContext context,
  bool ur,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ur ? 'مدد ہمیشہ دستیاب ہے' : 'Help is always here',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Text(
            ur
                ? 'اگر آپ کو الجھن ہو تو کسی قابلِ اعتماد بڑے کو بتائیں۔ آپ کھیل روک سکتے ہیں اور کسی بھی وقت باہر جا سکتے ہیں۔'
                : 'If you feel unsure, tell a trusted grown-up. You can pause the game and leave whenever you want.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ur ? 'ٹھیک ہے' : 'Got it'),
          ),
        ],
      ),
    ),
  ),
);
