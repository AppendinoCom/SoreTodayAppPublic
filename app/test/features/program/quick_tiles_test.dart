import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/program/quick_start_row.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

Widget _app(Widget child, double scale) => MaterialApp(
  theme: appTheme(Brightness.light),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(375, 812),
      textScaler: TextScaler.linear(scale),
    ),
    child: Scaffold(body: Center(child: child)),
  ),
);

QuickTile _tile(String key, String label, String? caption) => QuickTile(
  key: ValueKey(key),
  icon: Icons.add_rounded,
  label: label,
  caption: caption,
  color: Colors.teal,
  tint: Colors.white,
  onTap: () {},
);

/// Reported: the three quick starts had three heights.
void main() {
  for (final scale in [1.0, 2.0]) {
    for (final captions in [true, false]) {
      testWidgets('the tiles are equally tall at text scale $scale '
          '(${captions ? 'with' : 'partly without'} captions)', (tester) async {
        tester.view.physicalSize = const Size(375 * 3, 812 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            QuickTiles(
              tiles: [
                _tile('a', 'Empty', captions ? 'Add as you go' : null),
                _tile('b', 'Smart', 'Push · 45 min'),
                _tile(
                  'c',
                  'Cardio with a much longer name',
                  captions ? 'Intervals · Rower and more' : null,
                ),
              ],
            ),
            scale,
          ),
        );
        final heights = [
          for (final key in ['a', 'b', 'c'])
            tester.getSize(find.byKey(ValueKey(key))).height,
        ];
        expect(heights.toSet(), hasLength(1), reason: '$heights');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a tile without a caption keeps the caption line', (
    tester,
  ) async {
    Future<double> heightOf(String? caption) async {
      await tester.pumpWidget(
        _app(SizedBox(width: 120, child: _tile('t', 'Empty', caption)), 1),
      );
      return tester.getSize(find.byKey(const ValueKey('t'))).height;
    }

    expect(await heightOf(null), await heightOf('Add as you go'));
  });
}
