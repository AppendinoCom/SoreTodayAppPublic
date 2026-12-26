import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/app/theme/script_fonts.dart';
import 'package:soretoday/domain/settings/app_language.dart';

/// Geist has no Chinese, Japanese, Korean or Hindi glyphs.
void main() {
  test('Chinese and Japanese are drawn by different fonts', () {
    expect(scriptFontsOf(AppLanguage.zh), ['PingFang SC']);
    expect(scriptFontsOf(AppLanguage.ja), ['Hiragino Sans']);
    expect(scriptFontsOf(AppLanguage.de), isEmpty);
  });

  test('the texts and the buttons of the theme name the font', () {
    final theme = appTheme(Brightness.light, language: AppLanguage.ko);
    const korean = ['Apple SD Gothic Neo'];
    expect(theme.textTheme.bodyMedium!.fontFamilyFallback, korean);
    for (final style in [
      theme.filledButtonTheme.style,
      theme.outlinedButtonTheme.style,
      theme.textButtonTheme.style,
    ]) {
      expect(style!.textStyle!.resolve({})!.fontFamilyFallback, korean);
    }
    expect(theme.appBarTheme.titleTextStyle!.fontFamilyFallback, korean);
  });

  testWidgets("a text keeps the app's font and gets the fallback", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light, language: AppLanguage.ja),
        locale: const Locale('en'),
        home: Material(child: Text('直', style: AppText.cardTitle)),
      ),
    );
    final text = tester.widget<RichText>(find.byType(RichText));
    expect(text.text.style!.fontFamily, AppFonts.sans);
    expect(text.text.style!.fontFamilyFallback, ['Hiragino Sans']);
  });

  testWidgets('only Hindi gets the whole height of its font', (tester) async {
    Future<double> height(AppLanguage language) async {
      await tester.pumpWidget(
        ScriptLineRoom(
          language: language,
          child: const Center(
            child: Text(
              'x',
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 20, height: 0.5),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(Text)).height;
    }

    final tight = await height(AppLanguage.en);
    expect(await height(AppLanguage.ja), tight);
    expect(await height(AppLanguage.hi), greaterThan(tight));
  });
}
