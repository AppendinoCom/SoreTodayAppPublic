import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';

import '../support/test_database.dart';

final _monday = DateTime.utc(2026, 11, 30, 18);

Routine _routine(String id, String name, {int sets = 3}) => Routine(
  id: id,
  name: name,
  slots: [
    Slot(
      id: '$id.press',
      exerciseId: 'press',
      sets: [for (var i = 0; i < sets; i++) const PlannedSet()],
    ),
  ],
);

void main() {
  late AppDatabase db;
  late RoutineRepository routines;

  setUp(() {
    db = testDatabase();
    routines = RoutineRepository(db);
  });
  tearDown(() => db.close());

  Future<List<String>> names() async => [
    for (final entry in await routines.all()) entry.routine.name,
  ];

  test('a new routine goes to the end and reads back whole', () async {
    await routines.save(_routine('a', 'Upper'), at: _monday);
    await routines.save(_routine('b', 'Lower', sets: 4), at: _monday);

    expect(await names(), ['Upper', 'Lower']);
    final lower = await routines.find('b');
    expect(lower!.slots.single.sets, hasLength(4));
    expect(lower.slots.single.sets.every((set) => set.rir == null), isTrue);
    expect(await routines.find('nope'), isNull);
  });

  test('saving again keeps the place and the day it was made', () async {
    await routines.save(_routine('a', 'Upper'), at: _monday);
    await routines.save(_routine('b', 'Lower'), at: _monday);
    final later = _monday.add(const Duration(days: 2));
    await routines.save(_routine('a', 'Upper body', sets: 5), at: later);

    expect(await names(), ['Upper body', 'Lower']);
    final upper = (await routines.all()).first;
    expect(upper.createdAt.toUtc(), _monday);
    expect(upper.updatedAt.toUtc(), later);
    expect(upper.routine.slots.single.sets, hasLength(5));
  });

  test('the lifter orders them, and one can go', () async {
    for (final (id, name) in [('a', 'A'), ('b', 'B'), ('c', 'C')]) {
      await routines.save(_routine(id, name), at: _monday);
    }
    await routines.reorder(['c', 'a']);
    expect(await names(), ['C', 'A', 'B']);

    await routines.delete('a');
    expect(await names(), ['C', 'B']);
    // The next new one still goes last.
    await routines.save(_routine('d', 'D'), at: _monday);
    expect(await names(), ['C', 'B', 'D']);
  });

  test('a routine knows when a workout was last started from it', () async {
    await routines.save(_routine('a', 'Upper'), at: _monday);
    await routines.save(_routine('b', 'Lower'), at: _monday);
    final workouts = WorkoutRepository(db);
    for (final day in [1, 3]) {
      await workouts.start(
        plan: _routine('a', 'Upper'),
        routineId: 'a',
        at: _monday.add(Duration(days: day)),
      );
    }

    final all = await routines.all();
    expect(
      all.first.lastTrainedAt!.toUtc(),
      _monday.add(const Duration(days: 3)),
    );
    expect(all.last.lastTrainedAt, isNull);
  });

  test('a restore puts routines back and replaces the ones it has', () async {
    await routines.save(_routine('a', 'Old upper'), at: _monday);
    await routines.save(_routine('x', 'Mine'), at: _monday);
    await routines.restoreAll([
      StoredRoutine(
        routine: _routine('b', 'Lower'),
        createdAt: _monday,
        updatedAt: _monday,
      ),
      StoredRoutine(
        routine: _routine('a', 'Upper'),
        createdAt: _monday,
        updatedAt: _monday,
      ),
    ]);

    expect(await names(), ['Mine', 'Lower', 'Upper']);
  });

  test('changes are announced', () async {
    final seen = expectLater(routines.changes(), emits(anything));
    await routines.save(_routine('a', 'Upper'), at: _monday);
    await seen;
  });
}
