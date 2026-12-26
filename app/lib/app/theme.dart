import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../domain/settings/app_language.dart';
import 'theme/page_transitions.dart';
import 'theme/palette.dart';
import 'theme/script_fonts.dart';

export 'theme/glass.dart';
export 'theme/palette.dart';

extension AppPaletteContext on BuildContext {
  /// Active colour palette: `context.c.card`, `context.c.ac`, ...
  AppPalette get c =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  /// Shadows of the active brightness: `context.shadows.card`.
  AppShadows get shadows => AppShadows.of(Theme.of(this).brightness);
}

/// Corner radii.
abstract final class AppRadii {
  static const double tile = 24;
  static const double card = 22;
  static const double cardSm = 18;
  static const double button = 18;
  static const double option = 16;
  static const double field = 12;
  static const double pill = 999;
}

/// Card shadows. The dark theme drops them and relies on borders.
class AppShadows {
  const AppShadows._(this.card);

  final List<BoxShadow> card;

  static const none = AppShadows._([]);
  static const light = AppShadows._([
    BoxShadow(color: Color(0x08000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A1A1D21), blurRadius: 18, offset: Offset(0, 6)),
  ]);

  static AppShadows of(Brightness brightness) =>
      brightness == Brightness.dark ? none : light;
}

/// Font families, bundled: Geist, and Geist Mono for counters.
abstract final class AppFonts {
  static const sans = 'Geist';
  static const mono = 'GeistMono';
}

/// The type scale. Styles carry no colour; tint with
/// `.copyWith(color: context.c.mu)`.
abstract final class AppText {
  static TextStyle _s(
    double size,
    FontWeight weight, {
    double em = 0,
    double? height,
    String family = AppFonts.sans,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: size * em,
    height: height,
  );

  static final big = _s(34, FontWeight.w600, em: -0.03, height: 1.1);
  static final screenTitle = _s(30, FontWeight.w600, em: -0.025, height: 1.15);
  static final detailTitle = _s(28, FontWeight.w600, em: -0.02, height: 1.15);
  static final section = _s(17, FontWeight.w600, em: -0.01, height: 1.25);
  static final cardTitle = _s(16, FontWeight.w600, height: 1.25);
  static final cardTitleSm = _s(15, FontWeight.w500, height: 1.25);
  static final bodyLg = _s(15, FontWeight.w400, height: 1.4);
  static final bodySm = _s(14, FontWeight.w400, height: 1.4);
  static final secondary = _s(13, FontWeight.w400, height: 1.35);
  static final caption = _s(12, FontWeight.w400, height: 1.3);
  static final button = _s(16, FontWeight.w600);
  static final tab = _s(11, FontWeight.w500);

  /// 11/600 label; apply `.toUpperCase()` to the text.
  static final eyebrow = _s(11, FontWeight.w600, em: 0.06);
  static final counter = _s(13, FontWeight.w500, family: AppFonts.mono);
}

/// The app's look in light and dark. [language] picks the fonts for the
/// scripts Geist does not have.
ThemeData appTheme(
  Brightness brightness, {
  AppLanguage language = AppLanguage.en,
}) {
  final fallback = scriptFontsOf(language);
  // A style set on a component replaces the inherited one, fonts and all.
  TextStyle own(TextStyle style) =>
      style.copyWith(fontFamilyFallback: fallback);
  final isDark = brightness == Brightness.dark;
  final c = isDark ? AppPalette.dark : AppPalette.light;
  final scheme = (isDark ? ColorScheme.dark : ColorScheme.light)(
    primary: c.ac,
    onPrimary: c.onAccent,
    primaryContainer: c.acl,
    onPrimaryContainer: c.acd,
    secondary: c.ac,
    onSecondary: c.onAccent,
    tertiary: c.bl,
    tertiaryContainer: c.bll,
    onTertiaryContainer: c.tx,
    surface: c.bg,
    onSurface: c.tx,
    onSurfaceVariant: c.mu,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.inputBg,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.seg,
    inverseSurface: c.inverse,
    onInverseSurface: c.onInverse,
    outline: c.bds,
    outlineVariant: c.bd,
    error: c.rd,
    onError: c.onAccent,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.button),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.option),
    borderSide: BorderSide(color: c.bd),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: AppFonts.sans,
    fontFamilyFallback: fallback,
    // Transparent: `AppBackground` paints the gradient behind every route,
    // and under each page while it moves (see `opaquePageTransitions`).
    scaffoldBackgroundColor: Colors.transparent,
    pageTransitionsTheme: opaquePageTransitions(
      (page) => AppBackground(child: page),
    ),
    canvasColor: c.bg,
    textTheme: _textTheme(c),
    extensions: [c, SetColors.of(c)],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      // A transparent bar is taken for a dark one; say what is behind it.
      systemOverlayStyle: systemBarStyleOf(brightness),
      titleTextStyle: own(AppText.section.copyWith(color: c.tx)),
      iconTheme: IconThemeData(color: c.tx),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: c.bd),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.ac,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.seg,
        disabledForegroundColor: c.li,
        textStyle: own(AppText.button),
        shape: buttonShape,
        minimumSize: const Size.fromHeight(56),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.tx,
        backgroundColor: c.card,
        side: BorderSide(color: c.bd),
        shape: buttonShape,
        minimumSize: const Size.fromHeight(56),
        textStyle: own(AppText.button),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ac,
        textStyle: own(AppText.button.copyWith(fontSize: 14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.inputBg,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: c.ac, width: 1.5),
      ),
      hintStyle: TextStyle(color: c.li),
    ),
    dialogTheme: DialogThemeData(
      // material_ui 1.12 lightened the default to the scrim at 32 %; keep
      // the barrier the app has always had.
      barrierColor: Colors.black54,
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.tile),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      modalBarrierColor: Colors.black54,
      backgroundColor: c.card,
      modalBackgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.tile),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.acl,
      elevation: 0,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => own(
          AppText.tab.copyWith(
            color: states.contains(WidgetState.selected) ? c.acd : c.mu,
          ),
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? c.acd : c.mu,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.ac,
      linearTrackColor: c.seg,
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? c.ac : c.seg,
      ),
      thumbColor: WidgetStateProperty.all(c.onScrim),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
  );
}

TextTheme _textTheme(AppPalette c) {
  TextStyle t(TextStyle style, [Color? color]) =>
      style.copyWith(color: color ?? c.tx);
  return TextTheme(
    displayLarge: t(AppText.big),
    displayMedium: t(AppText.screenTitle),
    displaySmall: t(AppText.detailTitle),
    headlineLarge: t(AppText.screenTitle),
    headlineMedium: t(AppText.detailTitle),
    headlineSmall: t(AppText.section),
    titleLarge: t(AppText.section),
    titleMedium: t(AppText.cardTitle),
    titleSmall: t(AppText.cardTitleSm),
    bodyLarge: t(AppText.bodyLg),
    bodyMedium: t(AppText.bodySm),
    bodySmall: t(AppText.caption, c.mu),
    labelLarge: t(AppText.cardTitleSm),
    labelMedium: t(AppText.caption.copyWith(fontWeight: FontWeight.w600)),
    labelSmall: t(AppText.tab),
  );
}

/// The page gradient behind every route.
class AppBackground extends StatelessWidget {
  const AppBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBarStyleOf(Theme.of(context).brightness),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.bgTop, c.bgBottom],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// System bars for drawing edge to edge: see-through status and
/// navigation bars whose icons can be read on the app's background.
SystemUiOverlayStyle systemBarStyleOf(Brightness brightness) {
  final icons = brightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarIconBrightness: icons,
    // iOS reads the brightness of what is behind the bar.
    statusBarBrightness: brightness,
    systemNavigationBarColor: const Color(0x00000000),
    systemNavigationBarDividerColor: const Color(0x00000000),
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}

/// Colours that tell the kinds of sets apart.
class SetColors extends ThemeExtension<SetColors> {
  const SetColors({
    required this.warmup,
    required this.working,
    required this.extension,
    required this.done,
    required this.onDone,
  });

  factory SetColors.of(AppPalette c) => SetColors(
    warmup: c.am,
    working: c.tx,
    extension: c.pu,
    done: c.gr,
    onDone: c.onAccent,
  );

  final Color warmup;
  final Color working;
  final Color extension;

  /// A set that is logged, and what is drawn on it.
  final Color done;
  final Color onDone;

  @override
  SetColors copyWith() => this;

  @override
  SetColors lerp(SetColors? other, double t) => other ?? this;
}
