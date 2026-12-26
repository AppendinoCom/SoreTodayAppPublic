import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/workout/workout_widgets.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('a sheet survives the inset below zero of a closing keyboard', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: const MediaQuery(
          data: MediaQueryData(viewInsets: EdgeInsets.only(bottom: -48)),
          child: Material(
            child: SheetFrame(title: 'Notes', child: Text('Body')),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('a badge is only as wide as its label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Material(
          child: Wrap(children: [TagBadge('SS 1/2', color: Colors.purple)]),
        ),
      ),
    );

    expect(tester.getSize(find.byType(TagBadge)).width, lessThan(200));
  });
}
