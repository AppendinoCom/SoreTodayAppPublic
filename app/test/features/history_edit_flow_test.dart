import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/features/workout/workout_screen.dart';

import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<Workout> second() async =>
      (await WorkoutRepository(db).find('second'))!;

  Future<void> openForEditing(
    WidgetTester tester, {
    String length = '1 h 05 min',
  }) async {
    await pumpTrainingApp(tester, db);
    await openHistory(tester);
    await tester.tap(find.text(length));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit workout'));
    await tester.pumpAndSettle();
  }

  testWidgets('a past workout is corrected and stays finished', (tester) async {
    final before = await second();
    await openForEditing(tester);

    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect(find.text('Editing'), findsOneWidget);
    // Reopening would date its end to today: not for an earlier workout.
    expect(find.text('Reopen'), findsNothing);

    // The first exercise is open already: no tap before correcting it.
    // Logged sets are folded to a line; a tap opens the fields.
    await tester.tap(
      find
          .ancestor(
            of: find.textContaining('85 kg'),
            matching: find.byKey(const ValueKey('logged_set_line')),
          )
          .first,
    );
    await tester.pumpAndSettle();
    final weight = find.widgetWithText(TextField, '85');
    expect(weight, findsOneWidget);
    await tester.enterText(weight, '87.5');
    await tester.pumpAndSettle();

    final after = await second();
    expect(after.completedAt, before.completedAt);
    final press = after.exercises.firstWhere((e) => e.exerciseId == 'press');
    final set = press.sets.firstWhere((s) => s.type == SetType.working);
    expect(set.weight, 87.5);

    await revealClear(tester, find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Workout finished'), findsOneWidget);
    expect(find.text('Editing'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a set is added to a past workout and logged within it', (
    tester,
  ) async {
    await openForEditing(tester, length: '50 min');

    // No need for the "extra sets" setting to correct a workout.
    await tester.tap(find.byTooltip('Add set').first);
    await tester.pumpAndSettle();
    final empty = find.widgetWithText(TextField, '');
    final count = empty.evaluate().length;
    await tester.enterText(empty.at(count - 1), '9');
    await tester.enterText(empty.at(count - 2), '70');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log set').last);
    await tester.pumpAndSettle();

    final first = (await WorkoutRepository(db).find('first'))!;
    final sets = first.exercises.single.sets;
    expect(sets, hasLength(3));
    // Dated within the workout, not today.
    expect(
      sets.last.loggedAt.isBefore(
        first.completedAt!.add(const Duration(seconds: 1)),
      ),
      isTrue,
    );
    await closeApp(tester);
  });

  testWidgets('its length is corrected, its sets move with its date', (
    tester,
  ) async {
    final before = await second();
    await openForEditing(tester);

    await revealClear(tester, find.text('Date & time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Date & time'));
    await tester.pumpAndSettle();
    expect(find.text('65 min'), findsOneWidget);
    await tester.tap(find.byTooltip('5 minutes longer'));
    await tester.pumpAndSettle();
    expect(find.text('70 min'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final after = await second();
    expect(after.startedAt, before.startedAt);
    expect(
      after.completedAt!.difference(after.startedAt),
      const Duration(minutes: 70),
    );
    await closeApp(tester);
  });

  test('moving a workout moves its sets by as much', () async {
    final before = await second();
    final later = before.startedAt.add(const Duration(days: 1, hours: 2));

    await WorkoutRepository(
      db,
    ).setTimes('second', startedAt: later, duration: const Duration(hours: 1));

    final after = await second();
    expect(after.startedAt, later);
    expect(after.completedAt, later.add(const Duration(hours: 1)));
    final shift = later.difference(before.startedAt);
    for (final (i, exercise) in after.exercises.indexed) {
      for (final (j, set) in exercise.sets.indexed) {
        expect(set.loggedAt, before.exercises[i].sets[j].loggedAt.add(shift));
      }
    }
  });
}
