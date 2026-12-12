import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/life_theme.dart';
import '../core/motion.dart';
import '../data/expanded_scenarios.dart';
import '../models/story.dart';
import '../state/app_state.dart';
import '../state/story_voice.dart';
import '../widgets/life_widgets.dart';
import '../widgets/body_safety_activity.dart';
import '../widgets/scene/game_ui.dart';
import '../widgets/scene/scene_backdrop.dart';
import '../widgets/typewriter_text.dart';

/// Status bar with light icons, for screens drawn over full-screen art.
const _sceneOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Color(0xFF0B1A2E),
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

class ScenarioIntroScreen extends StatelessWidget {
  const ScenarioIntroScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final story = expandedScenarios.firstWhere((item) => item.id == id);
    final locked = !state.canOpen(story);
    final ur = state.isUrdu;
    final reduceMotion = reduceMotionOf(context);
    final firstStep = story.steps.first;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _sceneOverlay,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1A2E),
        body: SceneLayout(
          reduceMotion: reduceMotion,
          backdrop: SceneBackdrop(
            scene: firstStep.scene,
            character: firstStep.character,
            imageAsset: story.coverImageAsset ?? firstStep.imageAsset,
            reduceMotion: reduceMotion,
            tint: story.color,
          ),
          hud: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                HudButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: state.tr('Back', 'واپس'),
                  color: LifeColors.coral,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                ),
                const Spacer(),
                if (locked) ...[
                  const Pill(
                    icon: Icons.lock_rounded,
                    label: 'Premium',
                    color: LifeColors.yellow,
                  ),
                  const SizedBox(width: 8),
                ],
                HudButton(
                  icon: Icons.volume_up_rounded,
                  tooltip: state.tr('Read aloud', 'پڑھ کر سنائیں'),
                  color: LifeColors.green,
                  onPressed: () => StoryVoice.instance.speak([
                    VoiceLine(story.title.get(ur), VoiceRole.narrator),
                    ...splitVoiceLines(
                      story.description.get(ur),
                      VoiceRole.narrator,
                    ),
                  ], urdu: ur),
                ),
                const SizedBox(width: 8),
                HudButton(
                  icon: Icons.support_agent_rounded,
                  tooltip: state.tr('Get help', 'مدد لیں'),
                  color: LifeColors.purple,
                  onPressed: () => showHelpSheet(context),
                ),
              ],
            ),
          ),
          picture: ScenePicture(
            scene: firstStep.scene,
            character: firstStep.character,
            label: '${story.title.get(ur)} story picture',
            imageAsset: story.coverImageAsset ?? firstStep.imageAsset,
            reduceMotion: reduceMotion,
            tint: story.color,
          ),
          panel: GlassPanel(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: story.color,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      story.icon,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        story.category.get(ur),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              ur
                                  ? '${story.steps.length} مناظر'
                                  : '${story.steps.length} scenes',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: LifeColors.hint,
                              ),
                            ),
                          ],
                        ).entrance(context),
                        const SizedBox(height: 12),
                        Text(
                          story.title.get(ur),
                          style: Theme.of(context).textTheme.headlineLarge,
                        ).entrance(context, index: 1),
                        const SizedBox(height: 8),
                        Text(
                          story.description.get(ur),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ).entrance(context, index: 2),
                        const SizedBox(height: 16),
                        Text(
                          ur ? 'آپ مشق کریں گے' : 'You will practise',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: story.practice
                              .asMap()
                              .entries
                              .map(
                                (entry) => _PracticeChip(
                                  text: entry.value.get(ur),
                                ).entrance(context, index: entry.key + 3),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              color: LifeColors.coral,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.tr(
                                  'Try this story with a grown-up. You can pause, leave, or open Help at any time. This is practice—not a test of real-life safety.',
                                  'یہ کہانی کسی بڑے کے ساتھ آزمائیں۔ آپ کسی بھی وقت رک سکتے، نکل سکتے یا مدد کھول سکتے ہیں۔ یہ مشق ہے، حقیقی حفاظت کا امتحان نہیں۔',
                                ),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: LifeColors.hint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (id == 's3') ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => context.push('/sim/s3'),
                            icon: const Icon(Icons.route_rounded),
                            label: Text(
                              ur
                                  ? 'سمولیٹر کے طور پر کھیلیں'
                                  : 'Play as simulator',
                            ),
                          ),
                        ],
                        TextButton.icon(
                          onPressed: () => showHelpSheet(context),
                          icon: const Icon(Icons.support_agent_rounded),
                          label: Text(
                            ur ? 'ابھی مدد چاہیے؟' : 'Need help now?',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: ChunkyButton(
                    color: locked ? LifeColors.purple : LifeColors.teal,
                    icon: locked
                        ? Icons.lock_open_rounded
                        : Icons.play_arrow_rounded,
                    label: locked
                        ? state.tr(
                            'Ask a grown-up to unlock',
                            'کھولنے کے لیے بڑے سے پوچھیں',
                          )
                        : (ur ? 'کہانی شروع کریں' : 'Start story'),
                    onPressed: () async {
                      if (locked) {
                        context.push('/paywall');
                        return;
                      }
                      StoryVoice.instance.stop();
                      await state.startScenario(story.id);
                      if (context.mounted) context.go('/story');
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PracticeChip extends StatelessWidget {
  const _PracticeChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 7, 12, 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD9EDE7), width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: LifeColors.green,
          size: 20,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
      ],
    ),
  );
}

/// The story player: every scene fills the screen, and the child answers in
/// a floating game panel over the art.
class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key});
  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  final textController = TextEditingController();
  final Set<String> selectedIds = {};
  List<StoryChoice> rankedChoices = [];
  String? interactionStepId;
  String? localFeedback;
  int groundingTaps = 0;
  bool listening = false;
  String? precachedStepId;

  /// The line for this scene has finished typing, so answers can show.
  bool textDone = false;

  /// The child tapped the picture to look at it without the panel.
  bool panelHidden = false;

  /// A right answer is celebrating before the story moves on.
  bool celebrating = false;
  String? pickedId;
  ChoiceTileState pickedState = ChoiceTileState.idle;
  int feedbackKey = 0;
  int burstCount = 0;
  String? rewardLabel;
  String? celebratedTerminalId;

  @override
  void dispose() {
    textController.dispose();
    StoryVoice.instance.stop();
    super.dispose();
  }

  /// What Dost and the story say on this scene, ready for the voice.
  List<VoiceLine> _voiceLines(StoryStep step, AppState state) {
    final ur = state.isUrdu;
    final base = step.speaker.en == 'Dost'
        ? VoiceRole.guide
        : VoiceRole.narrator;
    final lines = splitVoiceLines(step.text.get(ur), base);
    if (step.kind == StoryKind.choice || step.kind == StoryKind.multiChoice) {
      lines.add(
        VoiceLine(
          step.kind == StoryKind.choice
              ? state.tr('What would you do?', 'آپ کیا کریں گے؟')
              : state.tr('Pick all that are safe.', 'سب محفوظ چنیں۔'),
          VoiceRole.guide,
        ),
      );
      for (final (index, choice) in step.choices.indexed) {
        lines.add(
          VoiceLine(
            '${String.fromCharCode(65 + index)}. ${choice.text.get(ur)}',
            VoiceRole.child,
          ),
        );
      }
    }
    return lines;
  }

  void _readStep(StoryStep step, {bool force = false}) {
    final state = context.read<AppState>();
    if (!state.voiceOn && !force) return;
    StoryVoice.instance.speak(_voiceLines(step, state), urdu: state.isUrdu);
  }

  void _readCoaching(AppState state) {
    final text = state.coaching;
    if (!state.voiceOn || text == null) return;
    StoryVoice.instance.speak([
      VoiceLine(
        state.tr('Let’s think again.', 'آئیے دوبارہ سوچیں۔'),
        VoiceRole.guide,
      ),
      ...splitVoiceLines(text, VoiceRole.guide),
    ], urdu: state.isUrdu);
  }

  Future<void> _toggleVoice(AppState state, StoryStep step) async {
    final on = !state.voiceOn;
    await state.setVoice(on);
    if (!mounted) return;
    if (on) {
      _readStep(step);
    } else {
      StoryVoice.instance.stop();
    }
  }

  void _replay(AppState state, StoryStep step) {
    _readStep(step, force: true);
    if (!StoryVoice.instance.available.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.tr(
              'This phone has no voice for this language yet. A grown-up can add one in the phone’s text-to-speech settings.',
              'اس فون میں اس زبان کی آواز ابھی نہیں ہے۔ کوئی بڑا فون کی ٹیکسٹ ٹو اسپیچ سیٹنگز میں شامل کر سکتا ہے۔',
            ),
          ),
        ),
      );
    }
  }

  void _resetForStep(StoryStep step) {
    interactionStepId = step.id;
    selectedIds.clear();
    rankedChoices = List.of(step.choices);
    textController.clear();
    localFeedback = null;
    groundingTaps = 0;
    listening = false;
    textDone = false;
    panelHidden = false;
    celebrating = false;
    pickedId = null;
    pickedState = ChoiceTileState.idle;
  }

  void _celebrate(String label) {
    HapticFeedback.mediumImpact();
    setState(() {
      burstCount += 1;
      rewardLabel = label;
    });
  }

  void _gentleNudge() {
    HapticFeedback.lightImpact();
    setState(() => feedbackKey += 1);
  }

  /// Reduced-motion check that is safe inside tap handlers.
  bool get _calm =>
      context.read<AppState>().reduceMotion ||
      MediaQuery.disableAnimationsOf(context);

  Future<void> _pick(AppState state, StoryChoice choice) async {
    if (celebrating) return;
    final reduceMotion = _calm;
    if (choice.quality == ChoiceQuality.best) {
      StoryVoice.instance.stop();
      setState(() {
        celebrating = true;
        pickedId = choice.id;
        pickedState = ChoiceTileState.correct;
      });
      _celebrate(state.tr('Safe choice!', 'محفوظ انتخاب!'));
      if (!reduceMotion) {
        await Future<void>.delayed(const Duration(milliseconds: 850));
      }
      if (!mounted) return;
      await state.choose(choice);
      if (mounted) setState(() => celebrating = false);
      return;
    }
    await state.choose(choice);
    if (!mounted) return;
    HapticFeedback.lightImpact();
    setState(() {
      pickedId = choice.id;
      pickedState = ChoiceTileState.wrong;
      feedbackKey += 1;
    });
    _readCoaching(state);
  }

  Future<void> _finishWithCelebration(
    AppState state,
    Future<void> Function() advance, {
    String? label,
  }) async {
    if (celebrating) return;
    final reduceMotion = _calm;
    setState(() => celebrating = true);
    _celebrate(label ?? state.tr('Well done!', 'شاباش!'));
    if (!reduceMotion) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    if (!mounted) return;
    await advance();
    if (mounted) setState(() => celebrating = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final story = state.activeScenario;
    final step = state.activeStep;
    if (story == null || step == null) {
      return HomeFirstBackScope(
        child: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => context.go('/home'),
              child: Text(state.tr('Back to home', 'گھر واپس جائیں')),
            ),
          ),
        ),
      );
    }
    if (interactionStepId != step.id) {
      _resetForStep(step);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && interactionStepId == step.id) _readStep(step);
      });
    }
    _precacheNext(story, state.activeStepIndex);
    if (step.kind == StoryKind.terminal && celebratedTerminalId != step.id) {
      celebratedTerminalId = step.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => burstCount += 1);
      });
    }
    final ur = state.isUrdu;
    final reduceMotion = reduceMotionOf(context);
    final isGuide = step.speaker.en == 'Dost';
    final showAnswers = textDone || reduceMotion;

    return HomeFirstBackScope(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _sceneOverlay,
        child: Scaffold(
          backgroundColor: const Color(0xFF0B1A2E),
          resizeToAvoidBottomInset: true,
          body: SceneLayout(
            reduceMotion: reduceMotion,
            panelHidden: panelHidden,
            backdrop: SceneBackdrop(
              scene: step.scene,
              character: step.character,
              imageAsset: step.imageAsset,
              reduceMotion: reduceMotion,
              tint: story.color,
            ),
            hud: _hud(context, state, story, reduceMotion),
            picture: ScenePicture(
              scene: step.scene,
              character: step.character,
              label:
                  '${step.scene} scene with ${step.speaker.get(ur)} speaking',
              imageAsset: step.imageAsset,
              reduceMotion: reduceMotion,
              tint: story.color,
              showWhole: panelHidden,
              tapHint: panelHidden
                  ? state.tr(
                      'Tap to go back to the story',
                      'کہانی پر واپس جانے کے لیے ٹیپ کریں',
                    )
                  : state.tr(
                      'Tap to see the whole picture',
                      'پوری تصویر دیکھنے کے لیے ٹیپ کریں',
                    ),
              onTap: () => setState(() => panelHidden = !panelHidden),
            ),
            panel: _storyPanel(
              context,
              state,
              story,
              step,
              isGuide: isGuide,
              showAnswers: showAnswers,
              reduceMotion: reduceMotion,
            ),
            hiddenBar: _showPanelPill(state),
            overlays: [
              Positioned.fill(
                child: CelebrationBurst(
                  burstKey: burstCount == 0 || reduceMotion ? null : burstCount,
                  origin: const Alignment(0, .35),
                  pieces: step.kind == StoryKind.terminal ? 70 : 36,
                ),
              ),
              if (rewardLabel != null && !reduceMotion)
                Align(
                  alignment: const Alignment(0, -.15),
                  child: FloatingReward(
                    key: ValueKey(burstCount),
                    label: rewardLabel!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _precacheNext(LifeScenario story, int index) {
    final current = story.steps[index];
    if (precachedStepId == current.id) return;
    precachedStepId = current.id;
    final next = index + 1 < story.steps.length ? story.steps[index + 1] : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final asset in {current.imageAsset, next?.imageAsset}) {
        if (asset != null) precacheImage(AssetImage(asset), context);
      }
    });
  }

  Widget _hud(
    BuildContext context,
    AppState state,
    LifeScenario story,
    bool reduceMotion,
  ) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
    child: Row(
      children: [
        HudButton(
          icon: Icons.close_rounded,
          tooltip: state.tr('Pause and leave', 'روکیں اور نکلیں'),
          color: LifeColors.coral,
          onPressed: () => _pause(context),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                MediaQuery.sizeOf(context).width >= 520
                    ? '${story.title.get(state.isUrdu)}  •  ${state.activeStepIndex + 1}/${story.steps.length}'
                    : state.tr(
                        'Scene ${state.activeStepIndex + 1} of ${story.steps.length}',
                        'منظر ${state.activeStepIndex + 1} / ${story.steps.length}',
                      ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: lifeDisplayFont,
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Color(0x88000000), blurRadius: 6)],
                ),
              ),
              const SizedBox(height: 4),
              JourneyProgress(
                total: story.steps.length,
                current: state.activeStepIndex,
                reduceMotion: reduceMotion,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        CoinPill(coins: state.coins, reduceMotion: reduceMotion),
        const SizedBox(width: 6),
        HudButton(
          icon: Icons.lightbulb_rounded,
          tooltip: state.tr('Hint — 10 coins', 'اشارہ — ۱۰ سکے'),
          color: LifeColors.orange,
          badge: state.isPremium ? '${3 - state.hintsUsed}' : null,
          onPressed: () async {
            final message = await state.useHint();
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
            }
          },
        ),
        const SizedBox(width: 6),
        HudButton(
          icon: Icons.support_agent_rounded,
          tooltip: state.tr('Help', 'مدد'),
          color: LifeColors.purple,
          onPressed: () => showHelpSheet(context),
        ),
      ],
    ),
  );

  Widget _showPanelPill(AppState state) => Center(
    child: ChunkyButton(
      expand: false,
      color: LifeColors.teal,
      icon: Icons.menu_book_rounded,
      label: state.tr('Back to the story', 'کہانی پر واپس'),
      onPressed: () => setState(() => panelHidden = false),
    ),
  );

  Widget _storyPanel(
    BuildContext context,
    AppState state,
    LifeScenario story,
    StoryStep step, {
    required bool isGuide,
    required bool showAnswers,
    required bool reduceMotion,
  }) {
    final ur = state.isUrdu;
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogueBubble(
              key: ValueKey('bubble-${step.id}'),
              speaker: step.speaker.get(ur),
              isGuide: isGuide,
              color: story.color,
              reduceMotion: reduceMotion,
              voiceOn: state.voiceOn,
              replayLabel: state.tr('Read it again', 'دوبارہ سنیں'),
              voiceLabel: state.voiceOn
                  ? state.tr('Turn voice off', 'آواز بند کریں')
                  : state.tr('Turn voice on', 'آواز چلائیں'),
              onReplay: () => _replay(state, step),
              onToggleVoice: () => _toggleVoice(state, step),
              child: TypewriterText(
                key: ValueKey('text-${step.id}-$ur'),
                text: step.text.get(ur),
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                reduceMotion: reduceMotion,
                onComplete: () {
                  if (mounted && !textDone) setState(() => textDone = true);
                },
              ),
            ),
            if (!showAnswers)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  state.tr(
                    'Tap the words to read faster',
                    'تیز پڑھنے کے لیے الفاظ پر ٹیپ کریں',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: LifeColors.hint,
                  ),
                ),
              ),
            if (state.coaching != null) ...[
              const SizedBox(height: 12),
              _CoachingCard(
                key: ValueKey('coach-$feedbackKey-${state.coaching}'),
                text: state.coaching!,
              ),
            ],
            if (localFeedback != null) ...[
              const SizedBox(height: 12),
              _CoachingCard(
                key: ValueKey('local-$feedbackKey'),
                text: localFeedback!,
              ),
            ],
            if (showAnswers)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _interaction(context, state, story, step),
              ),
          ],
        ),
      ),
    );
  }

  Widget _interaction(
    BuildContext context,
    AppState state,
    LifeScenario story,
    StoryStep step,
  ) {
    final reduceMotion = reduceMotionOf(context);
    final ur = state.isUrdu;
    return switch (step.kind) {
      StoryKind.choice => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptLabel(
            icon: Icons.touch_app_rounded,
            text: state.tr('What would you do?', 'آپ کیا کریں گے؟'),
          ),
          ...step.choices.asMap().entries.map((entry) {
            final choice = entry.value;
            final index = entry.key;
            final disabled = state.disabledChoices.contains(choice.id);
            final tileState = pickedId == choice.id
                ? pickedState
                : (disabled ? ChoiceTileState.used : ChoiceTileState.idle);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ChoiceTile(
                key: ValueKey('choice-${choice.id}'),
                letter: String.fromCharCode(65 + index),
                text: choice.text.get(ur),
                state: tileState,
                reduceMotion: reduceMotion,
                onTap: disabled || celebrating
                    ? null
                    : () => _pick(state, choice),
              ).entrance(context, index: index),
            );
          }),
        ],
      ),
      StoryKind.checklist => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptLabel(
            icon: Icons.checklist_rounded,
            text: state.tr(
              'Tap everything that is true for you',
              'جو آپ کے لیے درست ہو اس پر ٹیپ کریں',
            ),
          ),
          ...step.choices.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ToggleTile(
                text: entry.value.text.get(ur),
                subtitle: ur
                    ? 'نہیں معلوم ہو تو خالی چھوڑ دیں'
                    : 'Leave unticked if you are not sure',
                selected: selectedIds.contains(entry.value.id),
                reduceMotion: reduceMotion,
                onChanged: (value) => setState(() {
                  value
                      ? selectedIds.add(entry.value.id)
                      : selectedIds.remove(entry.value.id);
                }),
              ).entrance(context, index: entry.key),
            ),
          ),
          const SizedBox(height: 4),
          ChunkyButton(
            icon: Icons.arrow_forward_rounded,
            label: ur
                ? 'ہر جواب قبول ہے — جاری رکھیں'
                : 'Every answer is okay — continue',
            onPressed: celebrating
                ? null
                : () => state.completeChecklist(Set.of(selectedIds)),
          ),
        ],
      ),
      StoryKind.multiChoice => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptLabel(
            icon: Icons.done_all_rounded,
            text: state.tr('Pick every safe step', 'ہر محفوظ قدم چنیں'),
          ),
          ...step.choices.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ToggleTile(
                text: entry.value.text.get(ur),
                selected: selectedIds.contains(entry.value.id),
                reduceMotion: reduceMotion,
                onChanged: (value) => setState(() {
                  value
                      ? selectedIds.add(entry.value.id)
                      : selectedIds.remove(entry.value.id);
                  localFeedback = null;
                }),
              ).entrance(context, index: entry.key),
            ),
          ),
          const SizedBox(height: 4),
          ChunkyButton(
            icon: Icons.fact_check_rounded,
            label: ur ? 'انتخاب چیک کریں' : 'Check my choices',
            onPressed: selectedIds.isEmpty || celebrating
                ? null
                : () async {
                    final expected = step.acceptedChoiceIds.toSet();
                    final correct =
                        selectedIds.length == expected.length &&
                        selectedIds.containsAll(expected);
                    if (!correct) {
                      localFeedback = ur
                          ? 'اچھی کوشش۔ مکمل محفوظ منصوبے کے لیے انتخاب دوبارہ دیکھیں۔'
                          : 'Good thinking. Review the choices once more for the complete safety plan.';
                      _gentleNudge();
                      return;
                    }
                    await _finishWithCelebration(
                      state,
                      () => state.completeInteraction(
                        correct: true,
                        interaction: 'multiChoice',
                        selectedIds: selectedIds.toList(),
                      ),
                      label: state.tr('Great plan!', 'زبردست منصوبہ!'),
                    );
                  },
          ),
        ],
      ),
      StoryKind.ranking => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptLabel(
            icon: Icons.swap_vert_rounded,
            text: state.tr(
              'Drag or use the arrows: best step at the top',
              'کھینچیں یا تیر استعمال کریں: بہترین قدم سب سے اوپر',
            ),
          ),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: true,
            itemCount: rankedChoices.length,
            proxyDecorator: (child, index, animation) => Material(
              color: Colors.transparent,
              elevation: 8,
              shadowColor: const Color(0x55000000),
              borderRadius: BorderRadius.circular(20),
              child: child,
            ),
            onReorderItem: (oldIndex, newIndex) => setState(() {
              HapticFeedback.selectionClick();
              final item = rankedChoices.removeAt(oldIndex);
              rankedChoices.insert(newIndex, item);
              localFeedback = null;
            }),
            itemBuilder: (context, index) {
              final choice = rankedChoices[index];
              return _RankTile(
                key: ValueKey(choice.id),
                rank: index + 1,
                text: choice.text.get(ur),
                canMoveUp: index > 0,
                canMoveDown: index < rankedChoices.length - 1,
                onMoveUp: () => setState(() {
                  final item = rankedChoices.removeAt(index);
                  rankedChoices.insert(index - 1, item);
                  localFeedback = null;
                }),
                onMoveDown: () => setState(() {
                  final item = rankedChoices.removeAt(index);
                  rankedChoices.insert(index + 1, item);
                  localFeedback = null;
                }),
              );
            },
          ),
          const SizedBox(height: 6),
          ChunkyButton(
            icon: Icons.sort_rounded,
            label: ur ? 'ترتیب چیک کریں' : 'Check this order',
            onPressed: celebrating
                ? null
                : () async {
                    final actual = rankedChoices
                        .map((item) => item.id)
                        .toList();
                    final correct =
                        actual.join('|') == step.acceptedChoiceIds.join('|');
                    if (!correct) {
                      localFeedback = ur
                          ? 'اچھی کوشش۔ سب سے پہلے قابلِ اعتماد مدد اور ثبوت، اور غیر محفوظ انتخاب آخر میں رکھیں۔'
                          : 'Good try. Put trusted support and evidence first, and the unsafe option last.';
                      _gentleNudge();
                      return;
                    }
                    await _finishWithCelebration(
                      state,
                      () => state.completeInteraction(
                        correct: true,
                        interaction: 'ranking',
                        selectedIds: actual,
                      ),
                      label: state.tr('Perfect order!', 'بہترین ترتیب!'),
                    );
                  },
          ),
        ],
      ),
      StoryKind.feeling => _FeelingPicker(
        value: state.feelingValue,
        isUrdu: ur,
        reduceMotion: reduceMotion,
        onChanged: state.updateFeeling,
        onContinue: state.completeFeeling,
      ),
      StoryKind.bodyMap => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: BodySafetyActivity(
            isUrdu: ur,
            onComplete: (selectedIds, correct) => state.completeInteraction(
              correct: correct,
              interaction: 'bodyMap',
              selectedIds: selectedIds,
            ),
          ),
        ),
      ),
      StoryKind.grounding => _GroundingGame(
        taps: groundingTaps,
        isUrdu: ur,
        reduceMotion: reduceMotion,
        onTap: () {
          if (groundingTaps >= 5) return;
          HapticFeedback.selectionClick();
          setState(() => groundingTaps += 1);
        },
        onFinish: celebrating
            ? null
            : () => _finishWithCelebration(
                state,
                () => state.completeInteraction(
                  correct: true,
                  interaction: 'grounding',
                ),
                label: state.tr('Calm and steady', 'پرسکون اور مضبوط'),
              ),
      ),
      StoryKind.text || StoryKind.mockVoice => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptLabel(
            icon: Icons.record_voice_over_rounded,
            text: state.tr(
              'Practise what you would say',
              'مشق کریں کہ آپ کیا کہیں گے',
            ),
          ),
          if (step.kind == StoryKind.mockVoice && state.isPremium) ...[
            _MicButton(
              listening: listening,
              reduceMotion: reduceMotion,
              label: listening
                  ? (ur ? 'ڈیمو سن رہا ہے…' : 'Demo listening…')
                  : (ur ? 'ڈیمو آواز آزمائیں' : 'Try demo voice'),
              onPressed: listening
                  ? null
                  : () async {
                      setState(() => listening = true);
                      await Future<void>.delayed(
                        const Duration(milliseconds: 800),
                      );
                      if (!mounted) return;
                      setState(() {
                        listening = false;
                        textController.text = ur
                            ? 'مجھے ایک غیر محفوظ بات بتانی ہے۔ براہِ کرم میری مدد کریں۔'
                            : 'I need to tell you about something unsafe. Please help me.';
                      });
                    },
            ),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: textController,
            onChanged: (_) => setState(() {}),
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: state.tr(
                'Type a practice sentence (not real personal details)',
                'مشق کا جملہ لکھیں (حقیقی ذاتی معلومات نہیں)',
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(
              () => textController.text = ur
                  ? 'مجھے کچھ ایسا بتانا ہے جس سے میں نے غیر محفوظ محسوس کیا۔ براہِ کرم میری مدد کریں۔'
                  : 'I need to tell you something that made me feel unsafe. Please help me.',
            ),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(
              state.tr('Use a guided example', 'رہنمائی والی مثال لیں'),
            ),
          ),
          const SizedBox(height: 6),
          ChunkyButton(
            icon: Icons.send_rounded,
            label: state.tr('Continue safely', 'محفوظ انداز میں جاری رکھیں'),
            onPressed: textController.text.trim().isEmpty || celebrating
                ? null
                : () => _finishWithCelebration(
                    state,
                    () => state.completeInteraction(
                      correct: true,
                      interaction: step.kind.name,
                    ),
                    label: state.tr('Brave voice!', 'بہادر آواز!'),
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            state.tr(
              'Demo transcript • No audio is recorded • Practice text is not saved',
              'ڈیمو عبارت • آواز ریکارڈ نہیں • مشق کا متن محفوظ نہیں',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: LifeColors.hint),
          ),
        ],
      ),
      StoryKind.terminal => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (index) => _PopIn(
                delay: Duration(milliseconds: 150 + index * 180),
                reduceMotion: reduceMotion,
                child: Icon(
                  Icons.star_rounded,
                  size: index == 1 ? 58 : 44,
                  color: LifeColors.yellow,
                  shadows: const [
                    Shadow(color: Color(0x55000000), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            color: LifeColors.yellow,
            foreground: LifeColors.navy,
            edgeColor: const Color(0xFFD99A1E),
            icon: Icons.celebration_rounded,
            label: state.tr('See what I practised', 'میری مشق دیکھیں'),
            onPressed: () async {
              final id = story.id;
              final score = await state.completeScenario();
              if (context.mounted) context.go('/debrief/$id/$score');
            },
          ),
        ],
      ),
      _ => ChunkyButton(
        icon: Icons.arrow_forward_rounded,
        label: ur ? 'جاری رکھیں' : 'Continue',
        onPressed: celebrating ? null : state.nextStep,
      ),
    };
  }

  Future<void> _pause(BuildContext context) async {
    final state = context.read<AppState>();
    StoryVoice.instance.stop();
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(state.tr('Pause story?', 'کہانی روکیں؟')),
        content: Text(
          state.tr(
            'Your place is saved on this device. You can continue from Home anytime.',
            'آپ کی جگہ اس ڈیوائس پر محفوظ ہے۔ آپ کسی بھی وقت ہوم سے جاری رکھ سکتے ہیں۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(state.tr('Keep playing', 'کھیلتے رہیں')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(state.tr('Save & leave', 'محفوظ کریں اور نکلیں')),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) context.go('/home');
  }
}

/// Speech bubble with a name tag sitting on its top edge.
class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    super.key,
    required this.speaker,
    required this.isGuide,
    required this.color,
    required this.reduceMotion,
    required this.child,
    required this.voiceOn,
    required this.replayLabel,
    required this.voiceLabel,
    required this.onReplay,
    required this.onToggleVoice,
  });

  final String speaker;
  final bool isGuide;
  final Color color;
  final bool reduceMotion;
  final Widget child;
  final bool voiceOn;
  final String replayLabel;
  final String voiceLabel;
  final VoidCallback onReplay;
  final VoidCallback onToggleVoice;

  @override
  Widget build(BuildContext context) {
    final bubble = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 18),
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 16),
          decoration: BoxDecoration(
            color: isGuide ? LifeColors.mint : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: (isGuide ? LifeColors.teal : color).withValues(alpha: .45),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: (isGuide ? LifeColors.teal : color).withValues(
                  alpha: .14,
                ),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: SizedBox(width: double.infinity, child: child),
        ),
        PositionedDirectional(
          start: 14,
          top: 0,
          child: SpeakerPlate(name: speaker, isGuide: isGuide, color: color),
        ),
        PositionedDirectional(
          end: 10,
          top: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: StoryVoice.instance.speaking,
                builder: (context, speaking, _) => HudButton(
                  icon: speaking
                      ? Icons.graphic_eq_rounded
                      : Icons.replay_rounded,
                  tooltip: replayLabel,
                  color: LifeColors.blue,
                  size: 38,
                  onPressed: onReplay,
                ),
              ),
              const SizedBox(width: 6),
              HudButton(
                icon: voiceOn
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                tooltip: voiceLabel,
                color: voiceOn ? LifeColors.green : const Color(0xFF9AA8B8),
                size: 38,
                onPressed: onToggleVoice,
              ),
            ],
          ),
        ),
      ],
    );
    if (reduceMotion) return bubble;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),
      child: bubble,
    );
  }
}

class _PromptLabel extends StatelessWidget {
  const _PromptLabel({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 4, right: 4),
    child: Row(
      children: [
        CandyIcon(icon: icon, color: LifeColors.purple, size: 32),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: lifeDisplayFont,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              height: 1.2,
              color: LifeColors.purple,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RankTile extends StatelessWidget {
  const _RankTile({
    super.key,
    required this.rank,
    required this.text,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final int rank;
  final String text;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final medal = switch (rank) {
      1 => LifeColors.yellow,
      2 => const Color(0xFFCFD8E3),
      3 => const Color(0xFFE7B48A),
      _ => LifeColors.mint,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 4, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: tint(medal, .1), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: medal.withValues(alpha: .25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tint(medal, .35), medal],
              ),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: shade(medal, .2).withValues(alpha: .4),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              '$rank',
              style: const TextStyle(
                fontFamily: lifeDisplayFont,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                height: 1.1,
                color: LifeColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.25),
            ),
          ),
          IconButton(
            tooltip: 'Move up',
            visualDensity: VisualDensity.compact,
            onPressed: canMoveUp ? onMoveUp : null,
            color: LifeColors.blue,
            icon: const Icon(Icons.arrow_circle_up_rounded, size: 30),
          ),
          IconButton(
            tooltip: 'Move down',
            visualDensity: VisualDensity.compact,
            onPressed: canMoveDown ? onMoveDown : null,
            color: LifeColors.orange,
            icon: const Icon(Icons.arrow_circle_down_rounded, size: 30),
          ),
        ],
      ),
    );
  }
}

/// Feelings check: a big face that changes with the slider, plus three
/// faces the child can simply tap. Every answer is accepted and unscored.
class _FeelingPicker extends StatelessWidget {
  const _FeelingPicker({
    required this.value,
    required this.isUrdu,
    required this.reduceMotion,
    required this.onChanged,
    required this.onContinue,
  });

  final double value;
  final bool isUrdu;
  final bool reduceMotion;
  final ValueChanged<double> onChanged;
  final VoidCallback onContinue;

  static const _faces = [
    (FeelingMood.calm, 'Calm', 'پرسکون', .15, Color(0xFF5CCB9A)),
    (FeelingMood.okay, 'Unsure', 'غیر یقینی', .5, Color(0xFFFFC83D)),
    (FeelingMood.worried, 'Worried', 'پریشان', .85, Color(0xFFFF8E7A)),
  ];

  int get _band => value < .34 ? 0 : (value < .67 ? 1 : 2);

  @override
  Widget build(BuildContext context) {
    final face = _faces[_band];
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: duration,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: face.$5.withValues(alpha: .22),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                  ),
                  child: child,
                ),
                child: FeelingFace(
                  key: ValueKey(_band),
                  mood: face.$1,
                  color: face.$5,
                  size: 76,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isUrdu ? face.$3 : face.$2,
                style: const TextStyle(
                  fontFamily: lifeDisplayFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 10,
                  activeTrackColor: face.$5,
                  inactiveTrackColor: Colors.white,
                  thumbColor: Colors.white,
                  overlayColor: face.$5.withValues(alpha: .2),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 14,
                    elevation: 4,
                  ),
                ),
                child: Slider(value: value, onChanged: onChanged),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _faces.asMap().entries.map((entry) {
                  final selected = entry.key == _band;
                  final item = entry.value;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: isUrdu ? item.$3 : item.$2,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(item.$4);
                      },
                      child: AnimatedScale(
                        scale: selected ? 1.18 : 1,
                        duration: duration,
                        curve: Curves.easeOutBack,
                        child: AnimatedContainer(
                          duration: duration,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: selected ? Colors.white : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? item.$5 : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: FeelingFace(
                            mood: item.$1,
                            color: item.$5,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                isUrdu
                    ? 'ہر احساس قبول ہے اور اس پر نمبر نہیں۔'
                    : 'Every feeling is accepted and unscored.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: LifeColors.hint,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ChunkyButton(
          icon: Icons.arrow_forward_rounded,
          label: isUrdu ? 'جاری رکھیں' : 'Continue',
          onPressed: onContinue,
        ),
      ],
    );
  }
}

/// Grounding: a slow breathing circle and five calm points to tap in turn.
class _GroundingGame extends StatelessWidget {
  const _GroundingGame({
    required this.taps,
    required this.isUrdu,
    required this.reduceMotion,
    required this.onTap,
    required this.onFinish,
  });

  final int taps;
  final bool isUrdu;
  final bool reduceMotion;
  final VoidCallback onTap;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final done = taps >= 5;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Semantics(
            button: !done,
            label: isUrdu
                ? 'سانس کا دائرہ، ${taps.clamp(0, 5)} میں سے ۵'
                : 'Breathing circle, ${taps.clamp(0, 5)} of 5',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: done ? null : onTap,
              child: BreathingOrb(
                reduceMotion: reduceMotion,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutBack,
                        ),
                        child: child,
                      ),
                      child: Text(
                        done ? '✓' : '${taps.clamp(0, 5)} / 5',
                        key: ValueKey(taps),
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: LifeColors.tealDark,
                        ),
                      ),
                    ),
                    Text(
                      done
                          ? (isUrdu ? 'بہت خوب' : 'Lovely')
                          : (isUrdu ? 'آہستہ سانس لیں' : 'Breathe slowly'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: LifeColors.tealDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(5, (index) {
            final lit = index < taps;
            final next = index == taps;
            return Semantics(
              button: true,
              label: 'Grounding point ${index + 1}',
              child: InkWell(
                onTap: next ? onTap : null,
                customBorder: const CircleBorder(),
                child: AnimatedScale(
                  scale: lit ? 1.08 : (next ? 1 : .9),
                  duration: duration,
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: duration,
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: lit ? LifeColors.teal : Colors.white,
                      border: Border.all(
                        color: next
                            ? LifeColors.yellow
                            : const Color(0xFFCFE3DE),
                        width: next ? 3 : 2,
                      ),
                      boxShadow: [
                        if (lit || next)
                          BoxShadow(
                            color: (lit ? LifeColors.teal : LifeColors.yellow)
                                .withValues(alpha: .4),
                            blurRadius: 12,
                          ),
                      ],
                    ),
                    child: Icon(
                      lit ? Icons.check_rounded : Icons.touch_app_rounded,
                      color: lit ? Colors.white : LifeColors.teal,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Text(
          isUrdu
              ? 'ہر نقطے پر آہستہ توجہ دیں۔ جلدی ضروری نہیں۔'
              : 'Notice each point slowly. There is no need to rush.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        AnimatedOpacity(
          opacity: done ? 1 : 0,
          duration: duration,
          child: IgnorePointer(
            ignoring: !done,
            child: ChunkyButton(
              icon: Icons.check_circle_rounded,
              label: isUrdu ? 'مکمل — جاری رکھیں' : 'Finished — continue',
              onPressed: done ? onFinish : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.listening,
    required this.reduceMotion,
    required this.label,
    required this.onPressed,
  });

  final bool listening;
  final bool reduceMotion;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    Widget icon = Icon(
      listening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
      color: Colors.white,
      size: 30,
    );
    if (listening && !reduceMotion) {
      icon = _Pulse(child: icon);
    }
    return Row(
      children: [
        Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onPressed,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CandyIcon(
                  icon: Icons.circle,
                  iconColor: Colors.transparent,
                  color: listening ? LifeColors.coral : LifeColors.pink,
                  size: 66,
                ),
                icon,
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: lifeDisplayFont,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween<double>(begin: .9, end: 1.15).animate(_controller),
    child: widget.child,
  );
}

class _PopIn extends StatelessWidget {
  const _PopIn({
    required this.delay,
    required this.reduceMotion,
    required this.child,
  });

  final Duration delay;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;
    final total = delay + const Duration(milliseconds: 450);
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, value, child) {
        final t = ((value - start) / (1 - start)).clamp(0.0, 1.0);
        return Transform.scale(
          scale: Curves.elasticOut.transform(t),
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Dost stepping in with a kind nudge after a choice to rethink.
class _CoachingCard extends StatelessWidget {
  const _CoachingCard({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final reduceMotion = reduceMotionOf(context);
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DA),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: LifeColors.yellow, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33FFB400),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CandyIcon(
            icon: Icons.tips_and_updates_rounded,
            color: LifeColors.orange,
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? 'آئیے دوبارہ سوچیں'
                      : 'Let’s think again',
                  style: const TextStyle(
                    fontFamily: lifeDisplayFont,
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF9A5B00),
                  ),
                ),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
    if (reduceMotion) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: .9 + .1 * value,
          alignment: AlignmentDirectional.topStart,
          child: child,
        ),
      ),
      child: card,
    );
  }
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool gatePassed = false;
  bool annual = true;
  final answer = TextEditingController();
  @override
  void dispose() {
    answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Grown-up area')),
    body: SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!gatePassed) ...[
                const Center(child: LifeLogo(size: 76)),
                const SizedBox(height: 24),
                Text(
                  'Ask a grown-up',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                const Text(
                  'This simple check helps keep purchase-style controls away from children.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: answer,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'What is 7 + 8?',
                    prefixIcon: Icon(Icons.calculate_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () {
                    if (answer.text.trim() == '15') {
                      setState(() => gatePassed = true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please ask a grown-up to try again.'),
                        ),
                      );
                    }
                  },
                  child: const Text('Continue'),
                ),
              ] else ...[
                const Center(
                  child: CircleAvatar(
                    radius: 43,
                    backgroundColor: LifeColors.yellow,
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      size: 49,
                      color: LifeColors.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Unlock every practice story',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                const Text(
                  'This is a simulated subscription for the offline FYP demo. No payment or billing occurs.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Monthly • PKR 499'),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Annual • PKR 3,999'),
                    ),
                  ],
                  selected: {annual},
                  onSelectionChanged: (value) =>
                      setState(() => annual = value.first),
                ),
                const SizedBox(height: 12),
                Text(
                  annual
                      ? 'Demo selection • Save 33% label only'
                      : 'Demo selection • Cancel anytime label only',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 18),
                const SoftCard(
                  color: LifeColors.mint,
                  child: Column(
                    children: [
                      _Feature(
                        icon: Icons.menu_book_rounded,
                        text: 'All 8 safety stories',
                      ),
                      _Feature(
                        icon: Icons.translate_rounded,
                        text: 'English and Urdu mode',
                      ),
                      _Feature(
                        icon: Icons.insights_rounded,
                        text: 'Practice history and full breakdown',
                      ),
                      _Feature(
                        icon: Icons.replay_rounded,
                        text: 'Replay and improvement rewards',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () async {
                    await context.read<AppState>().activatePremium();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Premium demo activated — no charge made.',
                          ),
                        ),
                      );
                      context.go('/home');
                    }
                  },
                  icon: const Icon(Icons.lock_open_rounded),
                  label: const Text('Activate premium demo'),
                ),
                TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Demo restore: no real purchase found.'),
                    ),
                  ),
                  child: const Text('Restore demo purchase'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, color: LifeColors.teal),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

Future<void> showHelpSheet(BuildContext context) {
  final state = context.read<AppState>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              state.tr('Pause. Move safe. Tell.', 'رکیں۔ محفوظ جائیں۔ بتائیں۔'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              state.tr(
                'If a story reminds you of something real, you can stop. Move near a safe person and tell a trusted adult in your life. If the first person cannot help, tell another.',
                'اگر کہانی کسی حقیقی بات کی یاد دلائے تو رک سکتے ہیں۔ محفوظ شخص کے قریب جائیں اور قابلِ اعتماد بڑے کو بتائیں۔ پہلا مدد نہ کرے تو دوسرے کو بتائیں۔',
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              color: LifeColors.mint,
              child: Text(
                state.tr(
                  'LifeIQ is a learning demo. It is not an emergency service and does not contact anyone for you.',
                  'LifeIQ سیکھنے کا ڈیمو ہے۔ یہ ہنگامی سروس نہیں اور آپ کی طرف سے کسی سے رابطہ نہیں کرتا۔',
                ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(state.tr('I understand', 'میں سمجھ گیا/گئی')),
            ),
          ],
        ),
      ),
    ),
  );
}
