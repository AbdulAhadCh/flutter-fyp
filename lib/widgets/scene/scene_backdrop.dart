import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/life_theme.dart';
import '../life_widgets.dart';
import 'game_ui.dart';

/// The story illustrations are landscape, 3:2.
const double sceneArtAspect = 3 / 2;

/// Soft, still, full-screen backdrop made from the scene's own picture.
///
/// It is heavily blurred and darkened, so it fills every screen shape with
/// the colours of the scene without any part of the picture being cut off
/// or moving. The sharp picture is shown on top in a [ScenePicture] card.
class SceneBackdrop extends StatelessWidget {
  const SceneBackdrop({
    super.key,
    required this.scene,
    required this.character,
    this.imageAsset,
    this.reduceMotion = false,
    this.tint,
  });

  final String scene;
  final String character;
  final String? imageAsset;
  final bool reduceMotion;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final asset = imageAsset;
    final base = tint ?? LifeColors.teal;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: shade(base, .55)),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 600),
            layoutBuilder: (current, previous) => Stack(
              fit: StackFit.expand,
              children: [...previous, if (current != null) current],
            ),
            child: KeyedSubtree(
              key: ValueKey(asset ?? scene),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 14,
                  sigmaY: 14,
                  tileMode: TileMode.mirror,
                ),
                child: asset == null
                    ? CustomPaint(
                        painter: StoryScenePainter(
                          scene: scene,
                          character: character,
                        ),
                      )
                    : Image.asset(
                        asset,
                        // A tiny decoded copy is enough for a blurred
                        // background and keeps memory low.
                        cacheWidth: 120,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0B1A2E).withValues(alpha: .55),
                  shade(base, .5).withValues(alpha: .35),
                  const Color(0xFF0B1A2E).withValues(alpha: .6),
                ],
              ),
            ),
          ),
          const IgnorePointer(child: CustomPaint(painter: _ConfettiPainter())),
        ],
      ),
    );
  }
}

/// A few faint stars and dots over the backdrop for a storybook feel.
/// They never move.
class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 26; i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final radius = 1.5 + random.nextDouble() * 3;
      paint.color = Colors.white.withValues(
        alpha: .06 + random.nextDouble() * .1,
      );
      if (i % 4 == 0) {
        _star(canvas, center, radius * 2.2, paint);
      } else {
        canvas.drawCircle(center, radius, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * .45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = c + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => false;
}

/// The story picture itself, in a rounded storybook frame.
///
/// The picture never moves. With [showWhole] the frame takes the picture's
/// own shape so nothing is cut off; otherwise it fills the frame and only a
/// little of the sides can be trimmed on narrow phones.
class ScenePicture extends StatelessWidget {
  const ScenePicture({
    super.key,
    required this.scene,
    required this.character,
    required this.label,
    this.imageAsset,
    this.reduceMotion = false,
    this.showWhole = false,
    this.onTap,
    this.tint,
    this.tapHint,
  });

  final String scene;
  final String character;
  final String label;
  final String? imageAsset;
  final bool reduceMotion;
  final bool showWhole;
  final VoidCallback? onTap;
  final Color? tint;

  /// Read out to screen readers, e.g. "Tap to see the whole picture".
  final String? tapHint;

  @override
  Widget build(BuildContext context) {
    final asset = imageAsset;
    final art = asset == null
        ? _fallback()
        : Image.asset(
            asset,
            fit: showWhole ? BoxFit.contain : BoxFit.cover,
            alignment: const Alignment(0, -.15),
            width: double.infinity,
            height: double.infinity,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _fallback(),
          );
    return Semantics(
      label: label,
      image: true,
      button: onTap != null,
      hint: tapHint,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: shade(tint ?? LifeColors.teal, .55)),
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 450),
                    switchInCurve: Curves.easeOut,
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: [...previous, if (current != null) current],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey('${asset ?? scene}-$showWhole'),
                      child: art,
                    ),
                  ),
                  if (onTap != null)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: IgnorePointer(
                        child: CandyIcon(
                          icon: showWhole
                              ? Icons.close_fullscreen_rounded
                              : Icons.open_in_full_rounded,
                          color: LifeColors.purple,
                          size: 34,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallback() => Stack(
    fit: StackFit.expand,
    children: [
      CustomPaint(
        painter: StoryScenePainter(scene: scene, character: character),
      ),
      if (tint != null) ColoredBox(color: tint!.withValues(alpha: .12)),
    ],
  );
}

/// Lays out a story scene so it fits any phone or tablet:
///
/// * portrait: top bar, then the framed picture, then the story card;
/// * landscape: top bar, then the picture on the left and the story card on
///   the right.
///
/// The story card takes the room it needs, but always leaves enough space
/// for the picture to stay clearly visible. When [panelHidden] is true the
/// card is swapped for [hiddenBar] and the picture grows to show the whole
/// illustration.
class SceneLayout extends StatelessWidget {
  const SceneLayout({
    super.key,
    required this.backdrop,
    required this.hud,
    required this.picture,
    required this.panel,
    this.panelHidden = false,
    this.hiddenBar,
    this.reduceMotion = false,
    this.overlays = const [],
  });

  final Widget backdrop;
  final Widget hud;
  final Widget picture;
  final Widget panel;
  final bool panelHidden;
  final Widget? hiddenBar;
  final bool reduceMotion;
  final List<Widget> overlays;

  static const double hudHeight = 64;
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return Stack(
      fit: StackFit.expand,
      children: [
        backdrop,
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final landscape = width > height * 1.15 && width >= 560;
              return Column(
                children: [
                  SizedBox(height: hudHeight, child: hud),
                  Expanded(
                    child: landscape
                        ? _landscape(width, height - hudHeight, duration)
                        : _portrait(width, height - hudHeight, duration),
                  ),
                ],
              );
            },
          ),
        ),
        ...overlays,
      ],
    );
  }

  Widget _portrait(double width, double height, Duration duration) {
    final cardWidth = math.min(width - 24, 760.0);
    // The picture keeps at least this much height, however long the card is.
    final pictureMin = math.min(cardWidth / 1.6, height * .32);
    final panelMax = math.max(140.0, height - pictureMin - _gap * 2);
    return Column(
      children: [
        Expanded(
          child: _PictureSlot(
            showWhole: panelHidden,
            duration: duration,
            child: picture,
          ),
        ),
        _panelSlot(
          duration,
          BoxConstraints(maxWidth: 760, maxHeight: panelMax),
          const EdgeInsets.fromLTRB(10, _gap, 10, 10),
        ),
      ],
    );
  }

  Widget _landscape(double width, double height, Duration duration) {
    final panelWidth = math.min(width * .48, 480.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _PictureSlot(
            showWhole: true,
            duration: duration,
            child: picture,
          ),
        ),
        SizedBox(
          width: panelWidth,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _panelSlot(
              duration,
              BoxConstraints(maxHeight: math.max(0, height - 10)),
              const EdgeInsets.fromLTRB(0, 0, 12, 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panelSlot(
    Duration duration,
    BoxConstraints constraints,
    EdgeInsets padding,
  ) {
    final child = panelHidden
        ? KeyedSubtree(
            key: const ValueKey('hidden-bar'),
            child: Padding(
              padding: padding,
              child: hiddenBar ?? const SizedBox.shrink(),
            ),
          )
        : KeyedSubtree(
            key: const ValueKey('panel'),
            child: Padding(
              padding: padding,
              child: ConstrainedBox(constraints: constraints, child: panel),
            ),
          );
    // With reduced motion the card swaps instantly. (A zero-length
    // AnimatedSize would try to finish its animation during layout.)
    if (duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(duration: duration, child: child),
    );
  }
}

/// Centres the picture card in the space left over and sizes it so the
/// story art stays fully readable.
class _PictureSlot extends StatelessWidget {
  const _PictureSlot({
    required this.child,
    required this.showWhole,
    required this.duration,
  });

  final Widget child;
  final bool showWhole;
  final Duration duration;

  static const double _maxWidth = 760;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final areaWidth = math.max(0.0, constraints.maxWidth - 24);
      final areaHeight = math.max(0.0, constraints.maxHeight - 8);
      double cardWidth;
      double cardHeight;
      if (showWhole) {
        // The frame follows the picture's own 3:2 shape (plus its border),
        // so the whole illustration is visible.
        cardWidth = math.min(
          math.min(areaWidth, _maxWidth),
          (areaHeight - 8) * sceneArtAspect + 8,
        );
        cardHeight = (cardWidth - 8) / sceneArtAspect + 8;
      } else {
        cardWidth = math.min(areaWidth, _maxWidth);
        // A little taller than the art so it reads big on phones, but never
        // so tall that more than about a sixth of the sides is trimmed.
        cardHeight = math.min(areaHeight, cardWidth / 1.25);
      }
      if (cardWidth < 40 || cardHeight < 40) return const SizedBox.shrink();
      return Center(
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: cardWidth,
          height: cardHeight,
          child: child,
        ),
      );
    },
  );
}
