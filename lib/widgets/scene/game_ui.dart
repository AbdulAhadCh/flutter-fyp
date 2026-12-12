import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/life_theme.dart';

/// Darker shade of [color], used for the raised edge of game buttons.
Color shade(Color color, [double amount = .28]) =>
    Color.lerp(color, const Color(0xFF0B1A2E), amount)!;

/// Lighter tint of [color], used for the shiny top of game buttons.
Color tint(Color color, [double amount = .35]) =>
    Color.lerp(color, Colors.white, amount)!;

/// Warm storybook card that holds the story text and answers.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 30,
    this.color = LifeColors.cream,
    this.opacity = .97,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius - 3),
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// A round, glossy "candy" badge with an icon: the house style for every
/// icon in the story player, so icons read as toys rather than system UI.
class CandyIcon extends StatelessWidget {
  const CandyIcon({
    super.key,
    required this.icon,
    this.color = LifeColors.teal,
    this.size = 44,
    this.iconColor = Colors.white,
    this.border = true,
  });

  final IconData icon;
  final Color color;
  final double size;
  final Color iconColor;
  final bool border;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tint(color, .25), color, shade(color, .12)],
        stops: const [0, .55, 1],
      ),
      border: border
          ? Border.all(color: Colors.white, width: size * .07)
          : null,
      boxShadow: [
        BoxShadow(
          color: shade(color, .3).withValues(alpha: .45),
          blurRadius: size * .2,
          offset: Offset(0, size * .1),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Shine on the top of the bubble.
        Positioned(
          top: size * .1,
          left: size * .2,
          right: size * .2,
          height: size * .24,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: .55),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Icon(
          icon,
          size: size * .5,
          color: iconColor,
          shadows: [
            Shadow(
              color: shade(color, .5).withValues(alpha: .5),
              offset: const Offset(0, 1.5),
              blurRadius: 2,
            ),
          ],
        ),
      ],
    ),
  );
}

/// Round candy button used in the top bar of a scene.
class HudButton extends StatelessWidget {
  const HudButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge,
    this.color = LifeColors.teal,
    this.size = 46,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? badge;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget button = Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: _Pressable(
          onTap: onPressed,
          child: CandyIcon(icon: icon, color: color, size: size),
        ),
      ),
    );
    if (badge != null) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: -4,
            top: -4,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LifeColors.pink,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return button;
  }
}

/// Squashes a little while pressed, like a soft toy.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (widget.onTap == null || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => _set(true),
    onTapUp: (_) => _set(false),
    onTapCancel: () => _set(false),
    onTap: widget.onTap == null
        ? null
        : () {
            HapticFeedback.lightImpact();
            widget.onTap!();
          },
    child: AnimatedScale(
      scale: _down ? .88 : 1,
      duration: const Duration(milliseconds: 90),
      child: widget.child,
    ),
  );
}

/// Chunky, glossy game button with a raised edge that presses down.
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

  static const _edge = 6.0;
  static const _radius = 26.0;

  void _set(bool value) {
    if (widget.onPressed == null || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final face = enabled ? widget.color : const Color(0xFFCBD2D9);
    final edge = enabled
        ? (widget.edgeColor ?? shade(widget.color, .3))
        : const Color(0xFFA9B2BC);
    final ink = enabled ? widget.foreground : const Color(0xFF6B7785);
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .28),
            ),
            child: Icon(widget.icon, color: ink, size: 21),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: lifeDisplayFont,
              color: ink,
              fontSize: 20,
              height: 1.15,
              fontWeight: FontWeight.w800,
              shadows: enabled
                  ? [
                      Shadow(
                        color: shade(face, .45).withValues(alpha: .45),
                        offset: const Offset(0, 1.5),
                      ),
                    ]
                  : null,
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
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: [
              if (!_down && enabled)
                BoxShadow(
                  color: edge.withValues(alpha: .35),
                  blurRadius: 16,
                  offset: const Offset(0, 9),
                ),
            ],
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: Colors.white.withValues(alpha: .55),
                width: 2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [tint(face, .22), face],
              ),
            ),
            child: Stack(
              children: [
                // Glossy stripe across the top half.
                Positioned(
                  left: 14,
                  right: 14,
                  top: 5,
                  height: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: Colors.white.withValues(alpha: enabled ? .28 : .2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: content,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Journey track: a fat candy bar that fills up as the story goes on, with
/// a glowing star buddy at the current spot and a trophy at the end.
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
    final fraction = total <= 1 ? 1.0 : (current / (total - 1)).clamp(0, 1);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 450);
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 26,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const knob = 26.0;
                final width = constraints.maxWidth;
                final travel = math.max(0.0, width - knob);
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .35),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                    AnimatedContainer(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      height: 14,
                      width: knob / 2 + travel * fraction,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 2),
                        gradient: const LinearGradient(
                          colors: [LifeColors.yellow, LifeColors.orange],
                        ),
                      ),
                    ),
                    // One little dot for each scene.
                    for (var i = 1; i < total - 1; i++)
                      Positioned(
                        left: knob / 2 + travel * i / (total - 1) - 2,
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= current
                                ? Colors.white
                                : Colors.white.withValues(alpha: .7),
                          ),
                        ),
                      ),
                    AnimatedPositioned(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      left: travel * fraction,
                      child: const CandyIcon(
                        icon: Icons.star_rounded,
                        color: LifeColors.gold,
                        size: knob,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedScale(
          scale: done ? 1.15 : 1,
          duration: duration,
          curve: Curves.easeOutBack,
          child: CandyIcon(
            icon: Icons.emoji_events_rounded,
            color: done ? LifeColors.orange : const Color(0xFF9AA8B8),
            size: 30,
          ),
        ),
      ],
    );
  }
}

/// A shiny gold coin drawn in code.
class GoldCoin extends StatelessWidget {
  const GoldCoin({super.key, this.size = 26});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(
        center: Alignment(-.35, -.4),
        colors: [Color(0xFFFFF1A8), LifeColors.yellow, Color(0xFFE09A00)],
        stops: [0, .55, 1],
      ),
      border: Border.all(color: const Color(0xFFC98400), width: size * .07),
    ),
    alignment: Alignment.center,
    child: Container(
      width: size * .62,
      height: size * .62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE6A300), width: size * .05),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.star_rounded,
        size: size * .46,
        color: const Color(0xFFC98400),
      ),
    ),
  );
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
      height: 40,
      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: LifeColors.yellow, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const GoldCoin(size: 28),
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
                fontFamily: lifeDisplayFont,
                color: Color(0xFF8A5A00),
                fontWeight: FontWeight.w800,
                fontSize: 18,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Name tag for whoever is talking. Dost gets a glowing sparkle badge.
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        isGuide
            ? const CandyIcon(
                icon: Icons.auto_awesome_rounded,
                color: LifeColors.teal,
                size: 40,
              )
            : Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tint(plateColor, .25), plateColor],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: plateColor.withValues(alpha: .4),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: lifeDisplayFont,
                    color: Colors.white,
                    fontSize: 19,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
        Transform.translate(
          offset: const Offset(-6, 0),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 14, 4),
            decoration: BoxDecoration(
              color: plateColor,
              borderRadius: const BorderRadiusDirectional.horizontal(
                end: Radius.circular(99),
              ),
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: plateColor.withValues(alpha: .35),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: lifeDisplayFont,
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                height: 1.25,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum ChoiceTileState { idle, correct, wrong, used }

/// Colour for each answer letter, so A, B, C and D feel like different
/// game pieces.
Color letterColor(String letter) => switch (letter) {
  'A' => LifeColors.blue,
  'B' => LifeColors.orange,
  'C' => LifeColors.lilac,
  _ => LifeColors.pink,
};

/// A big tappable answer card with a coloured letter bubble.
///
/// It turns green with a star and bounces when right, and gives a gentle
/// shake and a refresh mark when the child should think again.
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
    final accent = letterColor(letter);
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
        tint(accent, .45),
        accent,
        LifeColors.navy,
      ),
    };
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    Widget tile = AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        color: edge,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: edge.withValues(alpha: .3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: AnimatedContainer(
        duration: duration,
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 14, 10),
        decoration: BoxDecoration(
          color: face,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: edge, width: 2.5),
        ),
        child: Row(
          children: [
            switch (state) {
              ChoiceTileState.correct => CandyIcon(
                icon: Icons.star_rounded,
                color: badge,
                size: 42,
              ),
              ChoiceTileState.wrong || ChoiceTileState.used => CandyIcon(
                icon: Icons.refresh_rounded,
                color: badge,
                size: 42,
              ),
              ChoiceTileState.idle => _LetterBubble(
                letter: letter,
                color: badge,
              ),
            },
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: ink,
                  fontSize: 17,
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
        borderRadius: BorderRadius.circular(24),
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

class _LetterBubble extends StatelessWidget {
  const _LetterBubble({required this.letter, required this.color});
  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tint(color, .25), color],
      ),
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: .45),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Text(
      letter,
      style: TextStyle(
        fontFamily: lifeDisplayFont,
        color: Colors.white,
        fontSize: 21,
        height: 1.15,
        fontWeight: FontWeight.w800,
        shadows: [
          Shadow(color: shade(color, .5), offset: const Offset(0, 1.5)),
        ],
      ),
    ),
  );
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
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(!selected);
          },
          child: AnimatedContainer(
            duration: duration,
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE3F7EA) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? LifeColors.green : const Color(0xFFDDE5E3),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: (selected ? LifeColors.green : LifeColors.navy)
                      .withValues(alpha: selected ? .25 : .07),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedScale(
                  scale: selected ? 1.08 : 1,
                  duration: duration,
                  curve: Curves.easeOutBack,
                  child: selected
                      ? CandyIcon(icon: icon, color: LifeColors.green, size: 38)
                      : Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F6F5),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFC4D0CD),
                              width: 2.5,
                            ),
                          ),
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
                          fontSize: 16.5,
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
                              fontWeight: FontWeight.w600,
                              color: LifeColors.hint,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.star_rounded,
                    color: LifeColors.gold,
                    size: 22,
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
        padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE27A), LifeColors.gold],
          ),
          border: Border.all(color: Colors.white, width: 3.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldCoin(size: 34),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: lifeDisplayFont,
                color: Color(0xFF6B4300),
                fontSize: 24,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

enum FeelingMood { calm, okay, worried }

/// A friendly round face drawn in code (no emoji font needed), used by the
/// "how do you feel" step.
class FeelingFace extends StatelessWidget {
  const FeelingFace({
    super.key,
    required this.mood,
    required this.color,
    this.size = 56,
  });

  final FeelingMood mood;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tint(color, .3), color],
      ),
      border: Border.all(color: Colors.white, width: size * .06),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: .45),
          blurRadius: size * .18,
          offset: Offset(0, size * .08),
        ),
      ],
    ),
    child: CustomPaint(painter: _FacePainter(mood)),
  );
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood);
  final FeelingMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final ink = Paint()
      ..color = const Color(0xFF2B2140)
      ..style = PaintingStyle.fill;
    final line = Paint()
      ..color = const Color(0xFF2B2140)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * .065;
    final eyeY = w * .42;
    final eyeR = w * .065;
    if (mood == FeelingMood.calm) {
      // Relaxed closed eyes.
      for (final x in [w * .33, w * .67]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x, eyeY),
            width: w * .16,
            height: w * .12,
          ),
          math.pi,
          math.pi,
          false,
          line,
        );
      }
    } else {
      for (final x in [w * .34, w * .66]) {
        canvas.drawCircle(Offset(x, eyeY), eyeR, ink);
        canvas.drawCircle(
          Offset(x - eyeR * .35, eyeY - eyeR * .35),
          eyeR * .35,
          Paint()..color = Colors.white,
        );
      }
    }
    // Rosy cheeks.
    final cheek = Paint()..color = const Color(0x66FF6F91);
    canvas.drawCircle(Offset(w * .22, w * .6), w * .07, cheek);
    canvas.drawCircle(Offset(w * .78, w * .6), w * .07, cheek);
    final mouth = Path();
    switch (mood) {
      case FeelingMood.calm:
        mouth
          ..moveTo(w * .32, w * .62)
          ..quadraticBezierTo(w * .5, w * .8, w * .68, w * .62);
      case FeelingMood.okay:
        mouth
          ..moveTo(w * .36, w * .68)
          ..lineTo(w * .64, w * .68);
      case FeelingMood.worried:
        mouth
          ..moveTo(w * .34, w * .74)
          ..quadraticBezierTo(w * .5, w * .6, w * .66, w * .74);
        // Worried eyebrows.
        canvas.drawLine(
          Offset(w * .24, w * .3),
          Offset(w * .4, w * .26),
          line..strokeWidth = w * .05,
        );
        canvas.drawLine(Offset(w * .76, w * .3), Offset(w * .6, w * .26), line);
        line.strokeWidth = w * .065;
    }
    canvas.drawPath(mouth, line);
  }

  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) =>
      oldDelegate.mood != mood;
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
