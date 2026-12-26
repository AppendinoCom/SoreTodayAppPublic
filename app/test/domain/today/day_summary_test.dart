import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/records.dart';
import 'package:soretoday/domain/today/day_summary.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import 'today_builders.dart';

void main() {
  final today = CalendarDay(2026, 12, 9);
  final morning = DateTime(2026, 12, 9, 7);
  final evening = DateTime(2026, 12, 9, 18);
  final distanceIds = distanceExerciseIds(exercises.values);

  DaySummary summaryOf(List<Workout> log, {bool withRecords = true}) =>
      daySummary(
        log: log,
        day: today,
        titleOf: (w) => w.id,
        distanceIds: distanceIds,
        records: withRecords
            ? recordsByWorkout(log, distanceIds: distanceIds)
            : const {},
        modalities: {
          for (final w in log)
            if (w.id.startsWith('run')) w.id: CardioModality.outdoorRun,
        },
      );

  test('nothing finished today is an empty day', () {
    final yesterday = lifting('old', DateTime(2026, 12, 8, 7));
    expect(summaryOf([yesterday]).isEmpty, isTrue);
  });

  test('a workout still open is not in it', () {
    final open = Workout(id: 'open', startedAt: morning, exercises: const []);
    expect(summaryOf([open]).isEmpty, isTrue);
  });

  test('strength then a run: both, in order, with their own numbers', () {
    final log = [
      cardioWorkout('run', evening),
      lifting('lift', morning),
      lifting('old', DateTime(2026, 12, 1, 7)),
    ];
    final day = summaryOf(log);
    expect([for (final s in day.sessions) s.workoutId], ['lift', 'run']);

    final lift = day.sessions.first;
    expect(lift.isCardio, isFalse);
    expect(lift.sets, 3);
    expect(lift.volumeKg, 1500);
    expect(lift.meters, 0);
    expect(lift.duration, const Duration(minutes: 50));

    final run = day.sessions.last;
    expect(run.isCardio, isTrue);
    expect(run.modality, CardioModality.outdoorRun);
    expect(run.meters, 5200);
    expect(run.sets, 0, reason: 'a run is not counted in sets');
    expect(run.duration, const Duration(minutes: 31));

    expect(day.duration, const Duration(minutes: 81));
    expect(day.sets, 3);
    expect(day.volumeKg, 1500);
    expect(day.meters, 5200);
    expect(day.hasLifting, isTrue);
  });

  test('records count against everything before, and add up', () {
    // Squats were lighter a week ago: today's are heavier, a record. The
    // same squats again in the evening are no record any more.
    final log = [
      _lighter(lifting('earlier', DateTime(2026, 12, 2, 7))),
      lifting('lift', morning),
      lifting('again', evening),
      cardioWorkout('run', DateTime(2026, 12, 9, 20)),
    ];
    final day = summaryOf(log);
    expect(day.sessions.first.recordCount, greaterThan(0));
    expect(day.sessions[1].recordCount, 0);
    expect(
      day.recordCount,
      day.sessions.fold<int>(0, (n, s) => n + s.recordCount),
    );
    expect(day.recordExerciseIds.first, 'squat');
  });

  test('a run imported from Apple Health is part of the day, said so', () {
    final imported = cardioWorkout('run-hk', morning, importedFrom: 'apple');
    final day = summaryOf([imported], withRecords: false);
    expect(day.sessions.single.importedFrom, 'apple');
    expect(day.sessions.single.isCardio, isTrue);
    expect(day.hasLifting, isFalse);
  });
}

/// [workout] with every set 20 kg lighter.
Workout _lighter(Workout workout) => Workout(
  id: workout.id,
  startedAt: workout.startedAt,
  completedAt: workout.completedAt,
  exercises: [
    for (final e in workout.exercises)
      WorkoutExercise(
        exerciseId: e.exerciseId,
        sets: [
          for (final set in e.sets)
            LoggedSet(
              type: set.type,
              index: set.index,
              loggedAt: set.loggedAt,
              weight: (set.weight ?? 0) - 20,
              reps: set.reps,
            ),
        ],
      ),
  ],
);
