import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

import '../support/test_database.dart';

DayMove _move(CalendarDay from, CalendarDay to, {int hour = 8}) =>
    DayMove(from: from, to: to, movedAt: DateTime.utc(2026, 12, 3, hour));

void main() {
  late AppDatabase db;
  late WeekPlanRepository repository;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = testDatabase();
    repository = WeekPlanRepository(db);
  });
  tearDown(() => db.close());

  test('a day takes a routine, another one, then rests', () async {
    await repository.setDay(1, 'push');
    await repository.setDay(3, 'pull');
    await repository.setDay(1, 'legs');
    expect((await repository.plan()).routineByWeekday, {1: 'legs', 3: 'pull'});
    await repository.setDay(1, null);
    expect((await repository.plan()).routineByWeekday, {3: 'pull'});
  });

  test('a whole plan replaces the standing week', () async {
    await repository.setDay(2, 'arms');
    await repository.savePlan(const WeekPlan({1: 'push', 5: 'legs'}));
    expect((await repository.plan()).routineByWeekday, {1: 'push', 5: 'legs'});
  });

  test('moves are kept in the order they were made', () async {
    final wed = CalendarDay(2026, 12, 2), thu = CalendarDay(2026, 12, 3);
    final sun = CalendarDay(2026, 12, 6);
    await repository.addMove(_move(thu, sun, hour: 9));
    await repository.addMove(_move(wed, thu, hour: 7));
    final moves = await repository.moves();
    expect([for (final move in moves) move.from], [wed, thu]);
  });

  test('a new move forgets the moves of weeks that are over', () async {
    await repository.addMove(
      DayMove(
        from: CalendarDay(2026, 11, 23),
        to: CalendarDay(2026, 11, 24),
        movedAt: DateTime.utc(2026, 11, 23),
      ),
    );
    await repository.addMove(
      _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 4)),
    );
    expect((await repository.moves()).single.from, CalendarDay(2026, 12, 2));
  });

  test('putting the week back forgets only its moves', () async {
    final monday = CalendarDay(2026, 11, 30);
    await repository.addMove(
      _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 4)),
    );
    await repository.addMove(
      DayMove(
        from: CalendarDay(2026, 12, 8),
        to: CalendarDay(2026, 12, 9),
        movedAt: DateTime.utc(2026, 12, 8),
      ),
    );
    await repository.clearWeek(monday);
    expect((await repository.moves()).single.from, CalendarDay(2026, 12, 8));
  });

  test('a restore keeps each move once', () async {
    final move = _move(CalendarDay(2026, 12, 2), CalendarDay(2026, 12, 4));
    await repository.restore(const WeekPlan({1: 'push'}), [move]);
    await repository.restore(const WeekPlan(), [move]);
    expect((await repository.moves()).length, 1);
    // An empty plan in a backup does not wipe the lifter's week.
    expect((await repository.plan()).routineByWeekday, {1: 'push'});
  });

  test('trained days are the days a workout was started', () async {
    final workouts = WorkoutRepository(db);
    await workouts.start(at: DateTime(2026, 12, 1, 18));
    await workouts.start(at: DateTime(2026, 12, 3, 7));
    await workouts.start(at: DateTime(2026, 12, 8, 7));
    final trained = await repository.trainedDays(
      CalendarDay(2026, 11, 30),
      CalendarDay(2026, 12, 6),
    );
    expect(trained, {CalendarDay(2026, 12, 1), CalendarDay(2026, 12, 3)});
  });
}
