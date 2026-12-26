import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Brightness brightness, {
    required bool withAppBar,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: appTheme(brightness),
      builder: (context, child) => AppBackground(child: child!),
      home: Scaffold(
        appBar: withAppBar ? AppBar(title: const Text('Page')) : null,
        body: const SizedBox.expand(),
      ),
    ),
  );

  for (final brightness in Brightness.values) {
    final icons = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;

    testWidgets('the system bars are see-through with readable icons '
        'in the ${brightness.name} theme', (tester) async {
      await pump(tester, brightness, withAppBar: true);
      final style = SystemChrome.latestStyle!;
      // Android draws edge to edge: nothing paints the bars black.
      expect(style.statusBarColor, const Color(0x00000000));
      expect(style.systemNavigationBarColor, const Color(0x00000000));
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarIconBrightness, icons);
      expect(style.statusBarIconBrightness, icons);
      // iOS reads the brightness behind the bar.
      expect(style.statusBarBrightness, brightness);
    });

    test('screens with their own app bar style get the same bars '
        '(${brightness.name})', () {
      final style = systemBarStyleOf(brightness);
      expect(style.systemNavigationBarColor, const Color(0x00000000));
      expect(style.systemNavigationBarIconBrightness, icons);
    });
  }

  for (final withAppBar in [true, false]) {
    final page = withAppBar ? 'a page with an app bar' : 'a page without one';

    testWidgets('$page has dark status bar icons in the light theme', (
      tester,
    ) async {
      await pump(tester, Brightness.light, withAppBar: withAppBar);
      expect(
        SystemChrome.latestStyle!.statusBarIconBrightness,
        Brightness.dark,
      );
    });

    testWidgets('$page has light status bar icons in the dark theme', (
      tester,
    ) async {
      await pump(tester, Brightness.dark, withAppBar: withAppBar);
      expect(
        SystemChrome.latestStyle!.statusBarIconBrightness,
        Brightness.light,
      );
    });
  }
}
