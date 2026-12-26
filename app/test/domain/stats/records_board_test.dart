import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/records.dart';
import 'package:soretoday/domain/stats/records_board.dart';

const _exercises = {
  'bench': Exercise(
    id: 'bench',
    name: 'Bench Press',
    primaryMuscles: ['chest'],
  ),
  'squat': Exercise(id: 'squat', name: 'Back Squat', primaryMuscles: ['quads']),
  'pullup': Exercise(id: 'pullup', name: 'Pull-up', primaryMuscles: ['lats']),
  'run': Exercise(
    id: 'run',
    name: 'Outdoor Run',
    inputMode: SetInputMode.distance,
  ),
};

LoggedSet _set(int i, {num? weight, int? reps, int? seconds, num? meters}) =>
    LoggedSet(
      type: SetType.working,
      index: i,
      loggedAt: DateTime(2026),
      weight: weight,
      reps: reps,
      seconds: seconds,
      meters: meters,
    );

Workout _workout(String id, DateTime at, Map<String, List<LoggedSet>> sets) =>
    Workout(
      id: id,
      startedAt: at,
      completedAt: at.add(const Duration(hours: 1)),
      exercises: [
        for (final MapEntry(:key, :value) in sets.entries)
          WorkoutExercise(exerciseId: key, sets: value),
      ],
    );

void main() {
  final monday = DateTime(2026, 12, 7, 18);
  final wednesday = DateTime(2026, 12, 9, 18);
  final friday = DateTime(2026, 12, 11, 18);

  final log = [
    _workout('w1', monday, {
      'bench': [_set(0, weight: 80, reps: 5), _set(1, weight: 60, reps: 12)],
      'squat': [_set(0, weight: 120, reps: 5)],
      'run': [_set(0, seconds: 1800, meters: 5000)],
    }),
    _workout('w2', wednesday, {
      'bench': [_set(0, weight: 85, reps: 3), _set(1, weight: 70, reps: 12)],
      'pullup': [_set(0, reps: 10)],
      'run': [_set(0, seconds: 3000, meters: 8000)],
    }),
    _workout('w3', friday, {
      'run': [_set(0, seconds: 1200, meters: 4000)],
    }),
  ];

  RecordsBoard board() => recordsBoard(workouts: log, exercises: _exercises);

  test('per exercise: heaviest, best 1RM and most reps, with the day', () {
    final bench = board().lifts.firstWhere((l) => l.exerciseId == 'bench');
    expect(bench.name, 'Bench Press');
    expect(bench.weight?.value, 85);
    expect(bench.weight?.at, wednesday);
    expect(bench.weight?.workoutId, 'w2');
    // 80 × 5 (≈ 93) beats 85 × 3 (≈ 92.4) and 70 × 12.
    expect(bench.oneRepMax?.weight, isNotNull);
    expect(bench.oneRepMax?.kind, RecordKind.oneRepMax);
    // Twelve reps twice: the heavier set holds it.
    expect(bench.reps?.value, 12);
    expect(bench.reps?.weight, 70);
    expect(bench.reps?.at, wednesday);
  });

  test('a body-weight exercise keeps its most reps', () {
    final pullUp = board().lifts.firstWhere((l) => l.exerciseId == 'pullup');
    expect(pullUp.weight, isNull);
    expect(pullUp.reps?.value, 10);
  });

  test('newest records first', () {
    expect(
      [for (final l in board().lifts) l.exerciseId],
      ['bench', 'pullup', 'squat'],
    );
  });

  test('cardio is apart: longest, farthest and fastest per activity', () {
    final b = board();
    expect(b.lifts.map((l) => l.exerciseId), isNot(contains('run')));
    final run = b.cardio.single;
    expect(run.modality, CardioModality.outdoorRun);
    expect(run.longest?.seconds, 3000);
    expect(run.farthest?.meters, 8000);
    // 4 km in 20 min: 5:00 per km beats 6:00 and 6:15.
    expect(run.fastest?.pace, 300);
    expect(run.fastest?.at, friday);
    expect(run.latest, friday);
    expect(run.exerciseId, 'run');
  });

  test('an empty log has no records', () {
    expect(
      recordsBoard(workouts: const [], exercises: _exercises).isEmpty,
      isTrue,
    );
  });

  test('search matches every word in any case', () {
    expect(matchesRecordQuery('Bench Press', 'bench'), isTrue);
    expect(matchesRecordQuery('Incline Bench Press', 'press incl'), isTrue);
    expect(matchesRecordQuery('Back Squat', 'bench'), isFalse);
    expect(matchesRecordQuery('Back Squat', '  '), isTrue);
  });
}
