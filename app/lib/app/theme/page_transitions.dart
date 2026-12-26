import 'package:material_ui/material_ui.dart';

/// The platform's own page transition (Cupertino slide with the back swipe
/// on iOS, Material's predictive back on Android), with every page painting
/// the app's background beneath itself.
///
/// The scaffolds are see-through so that one gradient shows behind all of
/// them. While two pages move against each other that would let the page
/// below show through the one sliding in, so each page carries its own
/// copy of the gradient.
class OpaquePageTransitionsBuilder extends PageTransitionsBuilder {
  const OpaquePageTransitionsBuilder({
    required this.platform,
    required this.background,
  });

  /// The transition this one draws, as Material picks it per platform.
  final PageTransitionsBuilder platform;

  /// What every page sits on.
  final Widget Function(Widget page) background;

  @override
  Duration get transitionDuration => platform.transitionDuration;

  @override
  Duration get reverseTransitionDuration => platform.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      platform.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => platform.buildTransitions<T>(
    route,
    context,
    animation,
    secondaryAnimation,
    background(child),
  );
}

/// Material's per-platform transitions, each made opaque by [background].
PageTransitionsTheme opaquePageTransitions(
  Widget Function(Widget page) background,
) {
  const platforms = PageTransitionsTheme();
  return PageTransitionsTheme(
    builders: {
      for (final MapEntry(:key, :value) in platforms.builders.entries)
        key: OpaquePageTransitionsBuilder(
          platform: value,
          background: background,
        ),
    },
  );
}
