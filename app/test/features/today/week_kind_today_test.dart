import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/week_kind.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import '../../support/under_bars.dart';
import '../../support/workouts_nav.dart';

void main() {
  testWidgets('the current week is marked a deload on the program page, '
      'no longer on Today', (tester) async {
    final db = testDatabase();
    addTearDown(db.close);
    await seedFixture(db);
    await pumpApp(tester, db);
    expect(find.byKey(const Key('week_kind_control')), findsNothing);
    await openProgramPage(tester);

    final control = find.byKey(const Key('week_kind_control'));
    await revealClear(tester, control);
    expect(find.text('This week: Normal'), findsOneWidget);
    expect(find.byKey(const Key('week_kind_badge_deload')), findsNothing);

    await tester.tap(control);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deload'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week_kind_done')));
    await tester.pumpAndSettle();

    expect(find.text('This week: Deload'), findsOneWidget);
    expect(find.byKey(const Key('week_kind_badge_deload')), findsOneWidget);
    final run = await ProgramRepository(db).activeRun();
    final week = run!.program.weeks[1];
    expect(week.kind, WeekKind.deload);
    expect(week.chosenKind, WeekKind.deload);
    await closeApp(tester);
  });
}
