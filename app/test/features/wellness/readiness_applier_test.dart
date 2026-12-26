import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/features/wellness/wellness.dart';

import '../../support/test_database.dart';

const _sets = [PlannedSet(rir: 2), PlannedSet(rir: 2), PlannedSet(rir: 2)];

const _plan = Routine(
  id: 'legs',
  name: 'Legs',
  slots: [
    Slot(id: 'a', exerciseId: 'squat', sets: _sets),
    Slot(id: 'b', exerciseId: 'curl', sets: _sets),
  ],
);

/// The workout screen opens while the day's answer is being put on the
/// workout, and loads again when the mark shows up (READINESS_PLAN.md §11.3).
void main() {
  test('who sees the mark sees the whole change with it', () async {
    final db = testDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final repository = container.read(workoutRepositoryProvider);
    final workout = await repository.start(
      plan: _plan,
      name: 'Legs',
      at: DateTime(2026, 7, 4, 10),
    );
    final seen = <Workout>[];
    final reads = <Future<void>>[];
    final follow = repository.changes().listen((_) {
      reads.add(repository.find(workout.id).then((read) => seen.add(read!)));
    });

    await container
        .read(readinessApplierProvider)
        .apply(workout, ReadinessEase.lighter);
    await pumpEventQueue();
    await Future.wait(reads);
    await follow.cancel();

    final marked = seen.where((read) => read.readiness != null).toList();
    expect(marked, isNotEmpty);
    for (final read in marked) {
      expect(read.exercises.map((exercise) => exercise.removedSets), [
        {
          SetType.working: [2],
        },
        {
          SetType.working: [2],
        },
      ]);
      final sets = read.plan!.slots.expand((slot) => slot.sets);
      expect(sets.map((set) => set.rir), everyElement(3));
    }
  });
}
