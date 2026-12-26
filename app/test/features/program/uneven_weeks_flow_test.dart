import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/plan/day_range.dart';
import 'package:soretoday/features/program/plan_text.dart';
import 'package:soretoday/features/program/schedule_card.dart';
import 'package:soretoday/features/program/week_card.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/uneven_program.dart';
import '../../support/workouts_nav.dart';

/// Week 1 of a program of five and six days by turns was trained from
/// Monday to Friday; today is Saturday, which only the even weeks train.
void main() {
  late AppDatabase db;
  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    final monday = CalendarDay(2026, 11, 30);
    await ProgramRepository(db).save(alternatingProgram);
    await ProgramRepository(db)
        .switchTo(alternatingProgram.id, at: monday.at(8, 0));
    await WorkoutRepository(db).saveAll([
      for (var day = 1; day <= 5; day++)
        trained(alternatingProgram, 1, 'd$day', monday.addDays(day - 1)),
    ]);
  });
  tearDown(() => db.close());

  Finder week(int number) => find.byWidgetPredicate(
    (widget) => widget is WeekCard && widget.week == number,
  );

  testWidgets('Today rests and names the Monday of the next week', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    expect(find.text('REST DAY'), findsOneWidget);
    expect(find.text('Up next · Monday · in 2 days'), findsOneWidget);
    expect(find.text('Week 2 · Day 1 · Squat'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the list of programs says how many days its weeks have', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programLibraryRoute);
    expect(find.text('5–6 training days'), findsOneWidget);
    await closeApp(tester);
  });

  test('a number of days reads as one or as a range', () {
    final en = AppLocalizationsEn();
    expect(daysPerWeekText(en, const DayRange(5, 6)), '5–6 days a week');
    expect(daysPerWeekText(en, const DayRange(1)), '1 day a week');
    expect(trainingDaysText(en, const DayRange(4)), '4 training days');
  });

  testWidgets('a week lists the days it has, its day of rest too', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programRoute);
    // The schedule is about the week the run is in: the second one.
    expect(
      find.descendant(
        of: find.byType(ScheduleCard),
        matching: find.text('Day 6: Arms'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(week(2));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: week(2), matching: find.text('Day 6: Arms')),
      findsOneWidget,
    );
    await tester.drag(week(2), const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: week(1), matching: find.text('Week 1')),
    );
    await tester.pumpAndSettle();
    Finder inFirst(String text) =>
        find.descendant(of: week(1), matching: find.text(text));
    expect(inFirst('Day 5: Pull'), findsOneWidget);
    expect(inFirst('Day 6: Arms'), findsNothing);
    expect(inFirst('Day 7: Rest'), findsOneWidget);
    expect(
      find.descendant(
        of: week(1),
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    await closeApp(tester);
  });
}
