import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/life_theme.dart';

/// Frosted cream panel that floats over the scene art.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 28,
    this.color = LifeColors.cream,
    this.opacity = .9,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: opacity),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.white.withValues(alpha: .7)),
        ),
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

/// Round translucent button used in the scene HUD.
class HudButton extends StatelessWidget {
  const HudButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: const Color(0x660B1A2E),
      shape: const CircleBorder(
        side: BorderSide(color: Color(0x55FFFFFF), width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
      ),
    );
    if (badge == null) return button;
    return Badge(
      label: Text(badge!),
      backgroundColor: LifeColors.yellow,
      textColor: LifeColors.navy,
      offset: const Offset(-2, 2),
      child: button,
    );
  }
}

/// Chunky, game-style button with a raised edge that presses down.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = LifeColors.teal,
    this.edgeColor,
    this.foreground = Colors.white,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color? edgeColor;
  final Color foreground;
  final bool expand;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  static const _edge = 5.0;

  Color get _edgeColor =>
      widget.edgeColor ??
      Color.lerp(widget.color, const Color(0xFF0B1A2E), .35)!;

  void _set(bool value) {
    if (widget.onPressed == null || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final face = enabled ? widget.color : const Color(0xFFCBD2D9);
    final edge = enabled ? _edgeColor : const Color(0xFFA9B2BC);
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: widget.foreground, size: 24),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: widget.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: .2,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(top: _down ? _edge : 0),
          padding: EdgeInsets.only(bottom: _down ? 0 : _edge),
          decoration: BoxDecoration(
            color: edge,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              if (!_down && enabled)
                BoxShadow(
                  color: edge.withValues(alpha: .35),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: face,
              borderRadius: BorderRadius.circular(22),
              gradient: enabled
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color.lerp(face, Colors.white, .18)!, face],
                    )
                  : null,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Journey bar: one segment per step, with a star waiting at the end.
class JourneyProgress extends StatelessWidget {
  const JourneyProgress({
    super.key,
    required this.total,
    required this.current,
    required this.reduceMotion,
  });

  final int total;
  final int current;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final done = current >= total - 1;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(total, (index) {
              final filled = index <= current;
              final active = index == current;
              return Expanded(
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  height: active ? 9 : 7,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: filled
                        ? (active ? LifeColors.yellow : LifeColors.teal)
                        : Colors.white.withValues(alpha: .35),
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      if (active)
                        BoxShadow(
                          color: LifeColors.yellow.withValues(alpha: .7),
                          blurRadius: 8,
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedScale(
          scale: done ? 1.25 : 1,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          child: Icon(
            Icons.star_rounded,
            size: 22,
            color: done ? LifeColors.yellow : Colors.white70,
          ),
        ),
      ],
    );
  }
}

/// Coin counter that bumps when the number changes.
class CoinPill extends StatelessWidget {
  const CoinPill({super.key, required this.coins, required this.reduceMotion});

  final int coins;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$coins practice coins',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
      decoration: BoxDecoration(
        color: const Color(0x660B1A2E),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0x55FFFFFF), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 12,
            backgroundColor: LifeColors.yellow,
            child: Icon(Icons.toll_rounded, size: 16, color: Color(0xFF8A5A00)),
          ),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: child,
            ),
            child: Text(
              '$coins',
              key: ValueKey(coins),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Name tag for whoever is talking. Dost gets a glowing sparkle.
class SpeakerPlate extends StatelessWidget {
  const SpeakerPlate({
    super.key,
    required this.name,
    required this.isGuide,
    required this.color,
  });

  final String name;
  final bool isGuide;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final plateColor = isGuide ? LifeColors.teal : color;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(5, 5, 14, 5),
      decoration: BoxDecoration(
        color: plateColor,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: plateColor.withValues(alpha: .45),
            blurRadius: isGuide ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white,
            child: isGuide
                ? const Icon(
                    Icons.auto_awesome_rounded,
                    size: 17,
                    color: LifeColors.teal,
                  )
                : Text(
                    name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    style: TextStyle(
                      color: plateColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

enum ChoiceTileState { idle, correct, wrong, used }

/// A big tappable answer card with a letter badge.
///
/// It turns green and bounces when right, and gives a gentle shake and
/// a refresh mark when the child should think again.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    required this.reduceMotion,
  });

  final String letter;
  final String text;
  final ChoiceTileState state;
  final VoidCallback? onTap;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final (Color face, Color edge, Color badge, Color ink) = switch (state) {
      ChoiceTileState.correct => (
        const Color(0xFFE3F7EA),
        LifeColors.green,
        LifeColors.green,
        LifeColors.navy,
      ),
      ChoiceTileState.wrong => (
        const Color(0xFFFFE9E5),
        LifeColors.coral,
        LifeColors.coral,
        LifeColors.navy,
      ),
      ChoiceTileState.used => (
        const Color(0xFFF1F2F4),
        const Color(0xFFD5DAE0),
        const Color(0xFFB8C0C9),
        LifeColors.hint,
      ),
      ChoiceTileState.idle => (
        Colors.white,
        const Color(0xFFD9E7E4),
        LifeColors.teal,
        LifeColors.navy,
      ),
    };
    Widget tile = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: edge,
        borderRadius: BorderRadius.circular(22),
      ),
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: edge, width: 2),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: switch (state) {
                ChoiceTileState.correct => const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                ),
                ChoiceTileState.wrong || ChoiceTileState.used => const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                ),
                ChoiceTileState.idle => Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: ink,
                  fontSize: 16.5,
                  height: 1.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    tile = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: tile,
      ),
    );
    if (!reduceMotion && state == ChoiceTileState.wrong) {
      tile = ShakeX(child: tile);
    }
    if (!reduceMotion && state == ChoiceTileState.correct) {
      tile = TweenAnimationBuilder<double>(
        tween: Tween(begin: .94, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.elasticOut,
        builder: (context, value, child) =>
            Transform.scale(scale: value, child: child),
        child: tile,
      );
    }
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: state == ChoiceTileState.used
          ? '$text, try a different answer'
          : text,
      excludeSemantics: true,
      child: tile,
    );
  }
}

/// A sticker-style tile that can be switched on and off.
class ToggleTile extends StatelessWidget {
  const ToggleTile({
    super.key,
    required this.text,
    required this.selected,
    required this.onChanged,
    required this.reduceMotion,
    this.subtitle,
    this.icon = Icons.check_rounded,
  });

  final String text;
  final String? subtitle;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final bool reduceMotion;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Semantics(
      checked: selected,
      label: text,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(!selected);
          },
          child: AnimatedContainer(
            duration: duration,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE3F7EA) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? LifeColors.green : const Color(0xFFDDE5E3),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (selected ? LifeColors.green : LifeColors.navy)
                      .withValues(alpha: selected ? .22 : .06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedScale(
                  scale: selected ? 1.12 : 1,
                  duration: duration,
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: duration,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: selected ? LifeColors.green : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? LifeColors.green
                            : const Color(0xFFB9C6C3),
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? Icon(icon, size: 20, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: const TextStyle(
                              fontSize: 13,
                              color: LifeColors.hint,
                            ),
                          ),
                        ),
                    ],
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

/// Gentle side-to-side wobble, played once when built.
class ShakeX extends StatelessWidget {
  const ShakeX({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 480),
    builder: (context, value, child) => Transform.translate(
      offset: Offset(math.sin(value * math.pi * 5) * 9 * (1 - value), 0),
      child: child,
    ),
    child: child,
  );
}

/// A one-shot burst of stars and confetti, used for right answers and
/// the end of a story. Pass a new [burstKey] to play it again.
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({
    super.key,
    required this.burstKey,
    this.origin = const Alignment(0, .2),
    this.pieces = 36,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Object? burstKey;
  final Alignment origin;
  final int pieces;
  final Duration duration;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  List<_Piece> _pieces = const [];

  @override
  void initState() {
    super.initState();
    _fire();
  }

  @override
  void didUpdateWidget(covariant CelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.burstKey != widget.burstKey) _fire();
  }

  void _fire() {
    if (widget.burstKey == null) return;
    final random = math.Random(widget.burstKey.hashCode);
    const palette = [
      LifeColors.yellow,
      LifeColors.teal,
      LifeColors.coral,
      LifeColors.green,
      Color(0xFF8DD3F6),
      Color(0xFFB79CF2),
    ];
    _pieces = List.generate(widget.pieces, (index) {
      final angle = -math.pi / 2 + (random.nextDouble() - .5) * math.pi * 1.5;
      return _Piece(
        angle: angle,
        speed: .45 + random.nextDouble() * .55,
        spin: (random.nextDouble() - .5) * 12,
        size: 6 + random.nextDouble() * 8,
        color: palette[index % palette.length],
        star: index % 3 == 0,
      );
    });
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BurstPainter(
          animation: _controller,
          pieces: _pieces,
          origin: widget.origin,
        ),
      ),
    ),
  );
}

class _Piece {
  const _Piece({
    required this.angle,
    required this.speed,
    required this.spin,
    required this.size,
    required this.color,
    required this.star,
  });
  final double angle;
  final double speed;
  final double spin;
  final double size;
  final Color color;
  final bool star;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.animation,
    required this.pieces,
    required this.origin,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Piece> pieces;
  final Alignment origin;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1) return;
    final start = origin.alongSize(size);
    final reach = math.min(size.width, size.height) * .55;
    for (final piece in pieces) {
      final travel = Curves.easeOutCubic.transform(t) * reach * piece.speed;
      final gravity = t * t * reach * .55;
      final position =
          start +
          Offset(
            math.cos(piece.angle) * travel,
            math.sin(piece.angle) * travel + gravity,
          );
      final alpha = (1 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);
      final paint = Paint()..color = piece.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(piece.spin * t);
      if (piece.star) {
        canvas.drawPath(_star(piece.size * .9), paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * .55,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  Path _star(double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * .45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) =>
      oldDelegate.pieces != pieces || oldDelegate.origin != origin;
}

/// "+10" style reward text that floats up and fades.
class FloatingReward extends StatelessWidget {
  const FloatingReward({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value < .7
            ? 1
            : (1 - (value - .7) / .3).clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(
          offset: Offset(0, -60 * value),
          child: Transform.scale(
            scale:
                .6 +
                Curves.elasticOut.transform(
                      (value * 1.6).clamp(0.0, 1.0).toDouble(),
                    ) *
                    .4,
            child: child,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: LifeColors.yellow,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFF8A5A00)),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: LifeColors.navy,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Large circle that slowly grows and shrinks to pace calm breathing.
class BreathingOrb extends StatefulWidget {
  const BreathingOrb({
    super.key,
    required this.reduceMotion,
    required this.child,
  });
  final bool reduceMotion;
  final Widget child;

  @override
  State<BreathingOrb> createState() => _BreathingOrbState();
}

class _BreathingOrbState extends State<BreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant BreathingOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _controller.stop();
      _controller.value = .5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final v = Curves.easeInOut.transform(_controller.value);
      return Container(
        width: 150 + v * 30,
        height: 150 + v * 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              LifeColors.mint,
              const Color(0xFFB9E8DA).withValues(alpha: .6 + v * .3),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: LifeColors.teal.withValues(alpha: .18 + v * .2),
              blurRadius: 24 + v * 20,
              spreadRadius: v * 6,
            ),
          ],
        ),
        child: child,
      );
    },
    child: widget.child,
  );
}
