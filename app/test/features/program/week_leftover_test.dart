import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/run/leftover_behavior.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show closeApp;
import '../../support/workouts_nav.dart';

/// The fixture's week 2 began in March and Today is in December: it has
/// Day 1: A (begun) and Day 2: B left, and it is the program's last week.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedFixture(db);
  });
  tearDown(() => db.close());

  Future<List<String>> skipped() async => [
    for (final day in (await ProgramRepository(db).activeRun())!.skipped)
      '${day.weekNumber}/${day.dayId}',
  ];

  Future<Object?> setting(String key) async =>
      (await SettingsRepository(db).all())[key];

  final card = find.byKey(const ValueKey('today_leftover'));

  testWidgets('Today asks about the days left; finishing skips them and '
      'Undo brings the question back', (tester) async {
    await pumpApp(tester, db);
    expect(card, findsOneWidget);
    expect(find.text('Week 2 has 2 days left'), findsOneWidget);
    expect(find.text('Do Day 1: A'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('leftover_next_week')));
    await tester.pumpAndSettle();
    expect(
      find.text('Day 1: A and Day 2: B skipped. The program is done.'),
      findsOneWidget,
    );
    expect(await skipped(), ['2/d1', '2/d2']);
    expect(card, findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await skipped(), isEmpty);
    expect(card, findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('"Do Day 1" answers for good, "Later" until tomorrow', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await tester.tap(find.byKey(const ValueKey('leftover_later')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    final later = LeftoverAnswer.of(await setting(LeftoverAnswer.settingKey))!;
    expect((later.carryOn, later.day), (false, '2026-12-05'));
    await closeApp(tester);

    await SettingsRepository(db).put(LeftoverAnswer.settingKey, null);
    await pumpApp(tester, db);
    await tester.tap(find.byKey(const ValueKey('leftover_carry_on')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    final answer = LeftoverAnswer.of(await setting(LeftoverAnswer.settingKey))!;
    expect(answer.carryOn, isTrue);
    expect(await skipped(), isEmpty);
    await closeApp(tester);
  });

  testWidgets('"Start the next week" skips by itself and says so', (
    tester,
  ) async {
    await SettingsRepository(db)
        .put(LeftoverBehavior.settingKey, LeftoverBehavior.nextWeek.value);
    await pumpApp(tester, db);
    expect(card, findsNothing);
    expect(
      find.text(
        'A new week started: Day 1: A and Day 2: B skipped. '
        'The program is done.',
      ),
      findsOneWidget,
    );
    expect(await skipped(), ['2/d1', '2/d2']);

    // Undo keeps the days and does not skip them again.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await skipped(), isEmpty);
    expect(card, findsNothing);
    await closeApp(tester);
  });

  testWidgets('"Carry on" asks nothing and says which day goes on', (
    tester,
  ) async {
    await SettingsRepository(db)
        .put(LeftoverBehavior.settingKey, LeftoverBehavior.carryOn.value);
    await pumpApp(tester, db);
    expect(card, findsNothing);
    expect(find.text('Week 2 goes on with Day 1: A.'), findsOneWidget);
    expect(await skipped(), isEmpty);
    await closeApp(tester);
  });

  testWidgets('a day is skipped from its menu on the program page and '
      'done anyway', (tester) async {
    await SettingsRepository(db)
        .put(LeftoverBehavior.settingKey, LeftoverBehavior.carryOn.value);
    await pumpApp(tester, db);
    await openProgramPage(tester);
    final menu = find.byKey(const ValueKey('day_menu_2_d2'));
    if (menu.evaluate().isEmpty) {
      await tester.tap(find.text('Week 2'));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this day'));
    await tester.pumpAndSettle();
    expect(await skipped(), ['2/d2']);
    expect(find.text('Skipped'), findsOneWidget);

    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Do it anyway'));
    await tester.pumpAndSettle();
    expect(await skipped(), isEmpty);
    expect(find.text('Day 2: B is up next again.'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the day up next is skipped from Today, with what comes next '
      'said before and after', (tester) async {
    // Without the begun workout, Day 2: B of week 1 is up next, not begun.
    await (db.delete(db.workouts)..where((w) => w.completedAt.isNull())).go();
    await SettingsRepository(db)
        .put(LeftoverBehavior.settingKey, LeftoverBehavior.carryOn.value);
    await pumpApp(tester, db);
    final skip = find.byKey(const ValueKey('today_skip_day'));
    await tester.ensureVisible(skip);
    await tester.pumpAndSettle();
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(find.text('Skip Day 2: B?'), findsOneWidget);
    expect(find.text('Next: Week 2 · Day 1: A'), findsOneWidget);
    // The last day of its week: no "rest of the week" to skip.
    expect(find.text('Skip the rest of week 1'), findsNothing);

    await tester.tap(find.text('Skip this day'));
    await tester.pumpAndSettle();
    expect(
      find.text('Day 2: B skipped. Next: Week 2 · Day 1: A'),
      findsOneWidget,
    );
    expect(await skipped(), ['1/d2']);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await skipped(), isEmpty);
    await closeApp(tester);
  });

  testWidgets('a day is skipped from its own page and done anyway there', (
    tester,
  ) async {
    await SettingsRepository(db)
        .put(LeftoverBehavior.settingKey, LeftoverBehavior.carryOn.value);
    await pumpApp(tester, db);
    await goTo(tester, programDayRoute(2, 'd2'));
    await tester.tap(find.byKey(const ValueKey('day_skip')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this day'));
    await tester.pumpAndSettle();
    expect(await skipped(), ['2/d2']);
    expect(find.text('Do it anyway'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('day_main_action')));
    await tester.pumpAndSettle();
    expect(await skipped(), isEmpty);
    expect(find.text('Day 2: B is up next again.'), findsOneWidget);
    await closeApp(tester);
  });
}
