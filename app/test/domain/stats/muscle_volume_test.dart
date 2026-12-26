import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/domain/stats/muscle_volume.dart';
import 'package:soretoday/domain/stats/volume_period.dart';

import '../../support/workout_builders.dart';

const _exercises = {
  'press': Exercise(
    id: 'press',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
    secondaryMuscles: [Muscle.triceps, Muscle.frontDelts],
  ),
  'row': Exercise(
    id: 'row',
    name: 'Row',
    primaryMuscles: [Muscle.back],
    secondaryMuscles: [Muscle.biceps],
  ),
  'plank': Exercise(id: 'plank', name: 'Plank'),
  'run': Exercise(id: 'run', name: 'Run', primaryMuscles: [Muscle.cardio]),
};

List<LoggedSet> _sets(int count, {SetType type = SetType.working}) => [
  for (var i = 0; i < count; i++) loggedSet(60, 8, type: type, index: i),
];

void main() {
  final week = VolumePeriod(DateTime(2026, 3, 2), DateTime(2026, 3, 9));

  MuscleVolume volumeOf(
    List<Workout> workouts, {
    Map<String, Exercise> exercises = _exercises,
    VolumePeriod? period,
  }) => muscleVolumeOf(VolumeIndex.of(workouts), exercises, period ?? week);

  group('setCredit', () {
    test('a working set counts whole, also one to failure', () {
      expect(setCredit(loggedSet(80, 8)), 1);
      expect(setCredit(loggedSet(80, 8, rir: 0)), 1);
    });

    test('a warm-up and a set with nothing logged count nothing', () {
      expect(setCredit(loggedSet(40, 10, type: SetType.warmup)), 0);
      expect(setCredit(loggedSet(null, null)), 0);
    });

    test('a set that continues the one before counts half', () {
      for (final type in [
        SetType.drop,
        SetType.partial,
        SetType.myoRep,
        SetType.extension,
      ]) {
        expect(setCredit(loggedSet(50, 6, type: type)), 0.5, reason: '$type');
      }
    });

    test('a set that covered a distance counts nothing', () {
      expect(setCredit(cardioSet(1800, 5000)), 0);
    });
  });

  group('volumeShares', () {
    test('primary muscles whole, secondary ones half', () {
      expect(volumeShares(_exercises['press']!), {
        Muscle.chest: 1,
        Muscle.triceps: 0.5,
        Muscle.frontDelts: 0.5,
      });
    });

    test('a region spreads over its muscles; the larger share wins', () {
      const exercise = Exercise(
        id: 'x',
        name: 'Pull-up',
        primaryMuscles: [Muscle.lats, Muscle.back],
        secondaryMuscles: [Muscle.lats, Muscle.biceps],
      );
      expect(volumeShares(exercise), {
        Muscle.lats: 1,
        Muscle.midBack: 1,
        Muscle.traps: 0.5,
        Muscle.lowerBack: 0.5,
        Muscle.biceps: 0.5,
      });
    });

    test('no muscles, cardio and unknown names add nothing', () {
      expect(volumeShares(_exercises['plank']!), isEmpty);
      expect(volumeShares(_exercises['run']!), isEmpty);
      expect(
        volumeShares(
          const Exercise(id: 'y', name: 'Y', primaryMuscles: ['Weak Point']),
        ),
        isEmpty,
      );
    });
  });

  group('muscleVolumeOf', () {
    test('is empty without history', () {
      final volume = volumeOf(const []);
      expect(volume.sets, isEmpty);
      expect(volume.ranked, isEmpty);
      expect(volume.perWeek(Muscle.chest), 0);
    });

    test('applies the half-set rule and ranks the muscles', () {
      final volume = volumeOf([
        workoutOn(DateTime(2026, 3, 3), {
          'press': [
            loggedSet(40, 10, type: SetType.warmup),
            ..._sets(3),
            loggedSet(50, 8, type: SetType.drop),
          ],
          'plank': _sets(3),
          'run': _sets(2),
          'gone': _sets(4),
        }),
      ]);
      // Three working sets and a drop: 3.5 for the chest, half of that
      // for the triceps and the front delts.
      expect(volume.sets, {
        Muscle.chest: 3.5,
        Muscle.triceps: 1.75,
        Muscle.frontDelts: 1.75,
      });
      expect(volume.ranked, [Muscle.chest, Muscle.frontDelts, Muscle.triceps]);
    });

    test('counts only workouts started in the period, at the week '
        'boundaries too', () {
      Workout at(DateTime start, String id) => Workout(
        id: id,
        startedAt: start,
        exercises: [WorkoutExercise(exerciseId: 'press', sets: _sets(2))],
      );
      final volume = volumeOf([
        at(DateTime(2026, 3, 1, 23, 59), 'sunday-before'),
        at(DateTime(2026, 3, 2), 'monday-midnight'),
        at(DateTime(2026, 3, 8, 23, 59), 'sunday-late'),
        at(DateTime(2026, 3, 9), 'next-monday'),
      ]);
      expect(volume.sets[Muscle.chest], 4);
    });

    test('a longer period gives sets per week', () {
      final period = volumePeriodOf(
        VolumeRange.fourWeeks,
        now: DateTime(2026, 3, 25),
      );
      final volume = volumeOf([
        for (final day in [3, 10, 17, 24])
          workoutOn(DateTime(2026, 3, day), {'press': _sets(5)}),
      ], period: period);
      expect(volume.sets[Muscle.chest], 20);
      expect(volume.perWeek(Muscle.chest), 5);
    });

    test('an exercise whose muscles changed counts for the new ones, '
        'its past sets too', () {
      final workouts = [
        workoutOn(DateTime(2026, 3, 3), {'row': _sets(4)}),
      ];
      expect(volumeOf(workouts).sets[Muscle.lats], 4);
      final changed = {
        ..._exercises,
        'row': const Exercise(
          id: 'row',
          name: 'Row',
          primaryMuscles: [Muscle.midBack],
          secondaryMuscles: [Muscle.rearDelts],
        ),
      };
      final volume = volumeOf(workouts, exercises: changed);
      expect(volume.sets, {Muscle.midBack: 4, Muscle.rearDelts: 2});
    });
  });

  group('sourcesOf', () {
    test('lists what fed a muscle, newest first', () {
      final workouts = [
        workoutOn(DateTime(2026, 3, 2), {
          'press': _sets(4),
          'row': _sets(3),
        }, id: 'mon'),
        workoutOn(DateTime(2026, 3, 5), {'press': _sets(2)}, id: 'thu'),
        workoutOn(DateTime(2026, 3, 12), {'press': _sets(2)}, id: 'later'),
      ];
      final sources = sourcesOf(
        'triceps',
        VolumeIndex.of(workouts),
        _exercises,
        week,
      );
      expect([for (final s in sources) s.entry.workoutId], ['thu', 'mon']);
      expect([for (final s in sources) s.sets], [1, 2]);
      expect(
        sourcesOf(Muscle.calves, VolumeIndex.of(workouts), _exercises, week),
        isEmpty,
      );
    });
  });

  test('a helper muscle gets half a set, the same in recovery and volume', () {
    final press = _exercises['press']!;
    expect(volumeShares(press)[Muscle.triceps], 0.5);
    expect(volumeShares(press), exerciseShares(press));
    expect(secondaryVolumeShare, secondaryShare);
  });

  test('a usual weekly range is offered for the muscles trained on '
      'purpose only', () {
    expect(usualWeeklySets(Muscle.chest), (10, 20));
    expect(usualWeeklySets('side delts'), (10, 20));
    expect(usualWeeklySets(Muscle.neck), isNull);
    expect(usualWeeklySets(Muscle.frontDelts), isNull);
  });
}
