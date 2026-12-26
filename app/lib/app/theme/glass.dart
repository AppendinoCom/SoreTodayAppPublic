import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// How much of the glass a device gets.
enum GlassLevel {
  /// Blurs what lies beneath and lets a little of it show through.
  blurred,

  /// No blur: a nearly opaque fill, for where a blur costs too much.
  frosted,

  /// Opaque, for those who asked the system for more contrast.
  solid,
}

/// The level of glass for a [platform] and the accessibility settings:
/// high contrast always turns it solid; Android, where many phones cannot
/// blur every frame cheaply, gets the frosted fill without the blur.
GlassLevel glassLevelFor({
  required TargetPlatform platform,
  required bool highContrast,
}) {
  if (highContrast) return GlassLevel.solid;
  return switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => GlassLevel.blurred,
    _ => GlassLevel.frosted,
  };
}

/// The one definition of the app's glass: the blur, the fill over it, the
/// hairline rim and the shadow of shapes that float over the content.
abstract final class Glass {
  static const double blur = 24;

  /// The level of glass here, overridable for tests and screenshots.
  static GlassLevel levelOf(BuildContext context) {
    final forced = GlassScope.maybeOf(context);
    if (forced != null) return forced;
    return glassLevelFor(
      platform: Theme.of(context).platform,
      highContrast: MediaQuery.highContrastOf(context),
    );
  }

  /// The fill over the blur: the card colour, a little see-through.
  static Color fillOf(BuildContext context, GlassLevel level) {
    final c = context.c;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alpha = switch (level) {
      GlassLevel.blurred => isDark ? 0.82 : 0.88,
      GlassLevel.frosted => 0.96,
      GlassLevel.solid => 1.0,
    };
    return c.card.withValues(alpha: alpha);
  }

  /// The rim: a hairline, stronger when contrast was asked for.
  static Color rimOf(BuildContext context, GlassLevel level) =>
      level == GlassLevel.solid
      ? context.c.tx.withValues(alpha: 0.3)
      : context.c.bds;

  /// The soft shadow under a floating shape.
  static List<BoxShadow> shadowOf(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.12),
        blurRadius: 28,
        offset: const Offset(0, 10),
      ),
    ];
  }
}

/// Forces a [GlassLevel] below it: for tests and screenshots.
class GlassScope extends InheritedWidget {
  const GlassScope({required this.level, required super.child, super.key});

  final GlassLevel level;

  static GlassLevel? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassScope>()?.level;

  @override
  bool updateShouldNotify(GlassScope oldWidget) => oldWidget.level != level;
}

/// A shape of glass floating over the content: the tab bar, the live
/// pill, the workout in progress. Blurs what is beneath it, fills it with
/// the card colour, draws the hairline rim and a soft shadow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.shape = const StadiumBorder(),
    this.shadow = true,
    super.key,
  });

  final Widget child;

  /// The outline; its side is drawn as the rim.
  final OutlinedBorder shape;

  /// Whether it casts the floating shadow.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final level = Glass.levelOf(context);
    final filled = DecoratedBox(
      decoration: ShapeDecoration(
        color: Glass.fillOf(context, level),
        shape: shape.copyWith(
          side: BorderSide(color: Glass.rimOf(context, level)),
        ),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: shadow ? Glass.shadowOf(context) : null,
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: level == GlassLevel.blurred
            ? BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: Glass.blur,
                  sigmaY: Glass.blur,
                ),
                child: filled,
              )
            : filled,
      ),
    );
  }
}

/// The glass behind a header that spans the width: clear while the page
/// rests at the top, glass with a hairline underneath once content
/// scrolls beneath it ([scrolledUnder]). Without [hairline] the glass
/// runs on into a bar pinned beneath it.
class GlassBarBackground extends StatelessWidget {
  const GlassBarBackground({
    required this.scrolledUnder,
    this.hairline = true,
    super.key,
  });

  final bool scrolledUnder;
  final bool hairline;

  static const _fade = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final level = Glass.levelOf(context);
    final fill = AnimatedContainer(
      duration: _fade,
      decoration: BoxDecoration(
        color: scrolledUnder
            ? Glass.fillOf(context, level)
            : Glass.fillOf(context, level).withValues(alpha: 0),
        border: Border(
          bottom: BorderSide(
            color: scrolledUnder && hairline
                ? Glass.rimOf(context, level)
                : Colors.transparent,
          ),
        ),
      ),
    );
    if (level != GlassLevel.blurred || !scrolledUnder) return fill;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: Glass.blur, sigmaY: Glass.blur),
        child: fill,
      ),
    );
  }
}
