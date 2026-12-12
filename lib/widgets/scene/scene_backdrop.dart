import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../life_widgets.dart';

/// Full-screen, still story art that the child can explore.
///
/// The picture always fills the whole screen. Because the illustrations are
/// landscape, a portrait phone only shows part of each one, so the camera
/// drifts slowly across the scene and the child can drag left or right to
/// look around. A new scene cross-fades in with a gentle camera settle.
/// Reduced motion keeps the picture centred and still, and cuts instantly.
class SceneBackdrop extends StatefulWidget {
  const SceneBackdrop({
    super.key,
    required this.scene,
    required this.character,
    required this.speaker,
    this.imageAsset,
    this.reduceMotion = false,
    this.onTap,
    this.tint,
  });

  final String scene;
  final String character;
  final String speaker;
  final String? imageAsset;
  final bool reduceMotion;
  final VoidCallback? onTap;

  /// Optional colour wash used for the code-drawn fallback scenes.
  final Color? tint;

  @override
  State<SceneBackdrop> createState() => _SceneBackdropState();
}

class _SceneBackdropState extends State<SceneBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );

  /// Horizontal camera position, -1 (left edge) to 1 (right edge).
  double _manualX = 0;
  bool _manual = false;
  Timer? _resumeTimer;

  @override
  void initState() {
    super.initState();
    _startDrift();
  }

  @override
  void didUpdateWidget(covariant SceneBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduceMotion != widget.reduceMotion) _startDrift();
    if (oldWidget.imageAsset != widget.imageAsset ||
        oldWidget.scene != widget.scene) {
      // Each new scene starts from the middle of the picture.
      _resumeTimer?.cancel();
      _manual = false;
      _manualX = 0;
      if (!widget.reduceMotion) _drift.value = .5;
    }
  }

  void _startDrift() {
    if (widget.reduceMotion) {
      _drift.stop();
      _drift.value = .5;
    } else {
      _drift.value = .5;
      _drift.repeat(reverse: true);
    }
  }

  double get _driftX {
    // Ease in and out so the camera lingers at each side of the scene.
    final eased = Curves.easeInOutSine.transform(_drift.value);
    return (eased * 2 - 1) * .7;
  }

  void _onDragStart(DragStartDetails details) {
    _resumeTimer?.cancel();
    setState(() {
      _manualX = _manual ? _manualX : (widget.reduceMotion ? 0 : _driftX);
      _manual = true;
    });
    _drift.stop();
  }

  void _onDragUpdate(DragUpdateDetails details, double travel) {
    if (travel <= 0) return;
    setState(() {
      _manualX = (_manualX - details.delta.dx / travel * 2).clamp(-1.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.reduceMotion) return;
    _resumeTimer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      // Continue the drift from wherever the child left the camera.
      final target = ((_manualX / .7).clamp(-1.0, 1.0) + 1) / 2;
      _drift.value = _inverseEase(target);
      setState(() => _manual = false);
      _drift.repeat(reverse: true);
    });
  }

  double _inverseEase(double y) {
    // easeInOutSine(t) = -(cos(pi t) - 1) / 2  =>  t = acos(1 - 2y) / pi
    return math.acos((1 - 2 * y).clamp(-1.0, 1.0)) / math.pi;
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 650);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        // How many pixels of picture are hidden off-screen at the sides.
        const imageAspect = 3 / 2;
        final coverWidth = math.max(size.width, size.height * imageAspect);
        final travel = coverWidth - size.width;
        return Semantics(
          label: '${widget.scene} scene with ${widget.speaker} speaking',
          image: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onHorizontalDragStart: travel > 8 ? _onDragStart : null,
            onHorizontalDragUpdate: travel > 8
                ? (details) => _onDragUpdate(details, travel)
                : null,
            onHorizontalDragEnd: travel > 8 ? _onDragEnd : null,
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: duration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, if (current != null) current],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 1.08, end: 1).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(widget.imageAsset ?? widget.scene),
                  child: AnimatedBuilder(
                    animation: _drift,
                    builder: (context, _) {
                      final x = _manual
                          ? _manualX
                          : (widget.reduceMotion ? 0.0 : _driftX);
                      return _art(Alignment(x, -.2));
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _art(Alignment alignment) {
    final asset = widget.imageAsset;
    if (asset == null) return _fallback();
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(
        painter: StoryScenePainter(
          scene: widget.scene,
          character: widget.character,
        ),
      ),
      if (widget.tint != null)
        ColoredBox(color: widget.tint!.withValues(alpha: .12)),
    ],
  );
}

/// Soft dark fades at the top and bottom of the screen so the HUD and the
/// story panel stay readable over any picture.
class SceneScrims extends StatelessWidget {
  const SceneScrims({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: Stack(
      fit: StackFit.expand,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 170,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8A0B1A2E), Color(0x000B1A2E)],
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: .55,
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000B1A2E), Color(0xA60B1A2E)],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Slow floating sparkles over the scene: Dost's magic in the air.
class SceneSparkles extends StatefulWidget {
  const SceneSparkles({super.key, this.count = 14, this.color});

  final int count;
  final Color? color;

  @override
  State<SceneSparkles> createState() => _SceneSparklesState();
}

class _SceneSparklesState extends State<SceneSparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  late final List<_Mote> _motes = List.generate(widget.count, (index) {
    final random = math.Random(index * 7919 + 13);
    return _Mote(
      x: random.nextDouble(),
      phase: random.nextDouble(),
      size: 1.5 + random.nextDouble() * 3,
      sway: .01 + random.nextDouble() * .03,
    );
  });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _SparklePainter(
          animation: _controller,
          motes: _motes,
          color: widget.color ?? const Color(0xFFFFF1C1),
        ),
        size: Size.infinite,
      ),
    ),
  );
}

class _Mote {
  const _Mote({
    required this.x,
    required this.phase,
    required this.size,
    required this.sway,
  });
  final double x;
  final double phase;
  final double size;
  final double sway;
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({
    required this.animation,
    required this.motes,
    required this.color,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Mote> motes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mote in motes) {
      final t = (animation.value + mote.phase) % 1;
      final y = size.height * (1 - t);
      final x =
          size.width *
          (mote.x + math.sin((t + mote.phase) * math.pi * 4) * mote.sway);
      // Fade in at the bottom, out at the top.
      final alpha = math.sin(t * math.pi) * .75;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(Offset(x, y), mote.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => false;
}
