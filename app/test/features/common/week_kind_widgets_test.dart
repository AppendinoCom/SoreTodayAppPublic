import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/features/common/week_kind_widgets.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: appTheme(brightness),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('a past easy week reads "an intro week" and "a deload week"', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      weekKindHistoryNote(l10n, WeekKind.intro),
      'Done in an intro week: not counted as progress.',
    );
    expect(
      weekKindHistoryNote(l10n, WeekKind.deload),
      'Done in a deload week: not counted as progress.',
    );
    expect(weekKindHistoryNote(l10n, WeekKind.normal), isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('badges name intro and deload weeks ($brightness)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const Column(
            children: [
              WeekKindBadge(WeekKind.normal),
              WeekKindBadge(WeekKind.intro),
              WeekKindBadge(WeekKind.deload),
            ],
          ),
          brightness: brightness,
        ),
      );

      expect(find.byKey(const Key('week_kind_badge_normal')), findsNothing);
      expect(find.text('Intro'), findsOneWidget);
      expect(find.text('Deload'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the picker offers three kinds and explains the picked one', (
    tester,
  ) async {
    var picked = WeekKind.normal;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => WeekKindPicker(
            selected: picked,
            hint: 'lighter?',
            onChanged: (kind) => setState(() => picked = kind),
          ),
        ),
      ),
    );

    expect(find.text('Week type'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.textContaining('Progress is tracked'), findsOneWidget);
    expect(find.text('lighter?'), findsOneWidget);

    await tester.tap(find.text('Deload'));
    await tester.pumpAndSettle();
    expect(picked, WeekKind.deload);
    expect(find.textContaining('A lighter week to recover'), findsOneWidget);

    await tester.tap(find.text('Intro'));
    await tester.pumpAndSettle();
    expect(picked, WeekKind.intro);
    expect(find.textContaining('Stay well short'), findsOneWidget);
  });

  testWidgets('the sheet gives back the kind picked', (tester) async {
    WeekKind? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showWeekKindSheet(
              context,
              title: 'Week 3',
              current: WeekKind.normal,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deload'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week_kind_done')));
    await tester.pumpAndSettle();

    expect(result, WeekKind.deload);
  });
}
