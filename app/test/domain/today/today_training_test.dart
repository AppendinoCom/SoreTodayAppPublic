import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/today/cardio_today.dart';
import 'package:soretoday/domain/today/smart_entry.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import 'today_builders.dart';

void main() {
  // Wednesday 9 December 2026, evening.
  final now = DateTime(2026, 12, 9, 19);
  final today = CalendarDay(2026, 12, 9);

  TodayTraining at(
    DateTime now, {
    List<Workout> workouts = const [],
    List<CardioActivity> cardio = const [],
    Set<String> imported = const {},
  }) => todayTraining(
    now: now,
    workouts: workouts,
    exercises: exercises,
    cardio: cardio,
    imported: imported,
  );

  group('today\'s training', () {
    test('nothing done', () {
      final t = at(now);
      expect(t.day, today);
      expect(t.lifted, isFalse);
      expect(t.didCardio, isFalse);
      expect(t.inProgress, isFalse);
      expect(smartEntry(t), isA<SmartForToday>());
      expect(cardioTodayEntry(t), isA<CardioForToday>());
    });

    test('strength done: lifted, with the muscles it worked', () {
      final t = at(now, workouts: [lifting('lift', DateTime(2026, 12, 9, 7))]);
      expect(t.lifted, isTrue);
      expect(t.strengthWorkoutIds, ['lift']);
      expect(t.trainedMuscles, {'quads', 'glutes'});
      expect(t.didCardio, isFalse);
      // No cardio planned or needed today: it is for tomorrow.
      expect(cardioTodayEntry(t), isA<CardioForLater>());
    });

    test('cardio done in the app', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('run', start)],
        cardio: [run('run', start)],
      );
      expect(t.lifted, isFalse);
      final done = t.cardioSessions.single;
      expect(done.modality, CardioModality.outdoorRun);
      expect(done.imported, isFalse);
      expect(done.minutes, 31);
      expect(done.km, 5.2);
    });

    test('cardio imported from Apple Health is seen and said so', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('hk', start)],
        cardio: [run('hk', start)],
        imported: {'hk'},
      );
      expect(t.cardioSessions.single.imported, isTrue);
      final entry = cardioTodayEntry(t) as CardioForLater;
      expect(entry.advice.why, AdviceWhy.doneToday);
      expect(entry.day.isTomorrow, isTrue);
      expect(entry.easyOnly, isFalse);
    });

    test('a run another device imported from Health Connect comes by sync '
        'and still says where it came from', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [
          cardioWorkout('hc', start, importedFrom: importedFromHealthConnect),
        ],
        cardio: [run('hc', start)],
      );
      final done = t.cardioSessions.single;
      expect(done.imported, isTrue);
      expect(done.importedFrom, importedFromHealthConnect);
    });

    test('both done', () {
      final t = at(
        now,
        workouts: [
          lifting('lift', DateTime(2026, 12, 9, 7)),
          cardioWorkout('run', DateTime(2026, 12, 9, 17)),
        ],
        cardio: [run('run', DateTime(2026, 12, 9, 17))],
      );
      expect(t.lifted, isTrue);
      expect(t.didCardio, isTrue);
      expect(smartEntry(t), isA<SmartForLater>());
      expect(cardioTodayEntry(t), isA<CardioForLater>());
    });

    test('a workout in progress leads to Continue', () {
      final open = Workout(
        id: 'open',
        startedAt: DateTime(2026, 12, 9, 18, 30),
        exercises: lifting('x', now).exercises,
      );
      final t = at(now, workouts: [open]);
      expect(t.openWorkoutId, 'open');
      expect(t.lifted, isFalse);
      expect((smartEntry(t) as SmartContinue).workoutId, 'open');
      // Lifting in progress is not a cardio session to go back to.
      expect(cardioTodayEntry(t), isA<CardioForToday>());
    });

    test('a cardio workout in progress leads to Continue on Cardio', () {
      final open = Workout(
        id: 'open',
        startedAt: DateTime(2026, 12, 9, 18, 30),
        exercises: cardioWorkout('x', now).exercises,
      );
      final t = at(
        now,
        workouts: [open],
        cardio: [run('open', DateTime(2026, 12, 9, 18, 30))],
      );
      expect((cardioTodayEntry(t) as CardioContinue).workoutId, 'open');
      expect(t.cardio, isEmpty, reason: 'not finished yet');
    });

    test('a workout left open overnight is not in progress', () {
      final open = Workout(
        id: 'open',
        startedAt: DateTime(2026, 12, 8, 6),
        exercises: lifting('x', now).exercises,
      );
      expect(at(now, workouts: [open]).inProgress, isFalse);
    });

    test('late evening: a workout at 23:00 is today\'s until midnight', () {
      final late = lifting('late', DateTime(2026, 12, 9, 23));
      expect(at(DateTime(2026, 12, 9, 23, 55), workouts: [late]).lifted, true);
    });

    test('just after midnight: last night\'s workout is yesterday\'s', () {
      final late = lifting('late', DateTime(2026, 12, 9, 23));
      final t = at(DateTime(2026, 12, 10, 0, 10), workouts: [late]);
      expect(t.day, CalendarDay(2026, 12, 10));
      expect(t.lifted, isFalse);
      expect(smartEntry(t), isA<SmartForToday>());
    });

    test('a few warm-up minutes of a lifting workout are no cardio', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [lifting('lift', start)],
        cardio: [run('lift', start, minutes: 5, meters: 900)],
      );
      expect(t.cardio, hasLength(1));
      expect(t.didCardio, isFalse);
      // The lifting covered today; a warm-up is no cardio.
      expect(cardioTodayEntry(t).advice.why, AdviceWhy.trainedToday);
    });
  });

  group('Smart after lifting', () {
    final lifted = at(
      now,
      workouts: [lifting('lift', DateTime(2026, 12, 9, 7))],
    );

    test('is for tomorrow without a plan', () {
      final entry = smartEntry(lifted) as SmartForLater;
      expect(entry.day.isTomorrow, isTrue);
      expect(entry.day.momentFor(now), DateTime(2026, 12, 10, 8));
    });

    test('is for the plan\'s next lifting day', () {
      final friday = PlannedSession(
        id: 'fri',
        day: CalendarDay(2026, 12, 11),
        kind: PlannedKind.strength,
      );
      final rest = PlannedSession(
        id: 'thu',
        day: CalendarDay(2026, 12, 10),
        kind: PlannedKind.rest,
      );
      final entry =
          smartEntry(lifted, upcoming: [friday, rest]) as SmartForLater;
      expect(entry.day.day, CalendarDay(2026, 12, 11));
      expect(entry.day.daysAway, 2);
      expect(entry.planned?.id, 'fri');
    });
  });

  group('Cardio after cardio', () {
    test('a hard run leaves more today easy only', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('run', start)],
        cardio: [run('run', start, hard: true)],
      );
      expect((cardioTodayEntry(t) as CardioForLater).easyOnly, isTrue);
    });

    test('a long run too', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('run', start)],
        cardio: [run('run', start, minutes: 70, meters: 12500)],
      );
      expect((cardioTodayEntry(t) as CardioForLater).easyOnly, isTrue);
    });

    test('the next session is the plan\'s next cardio day', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('run', start)],
        cardio: [run('run', start)],
      );
      final saturday = PlannedSession(
        id: 'sat',
        day: CalendarDay(2026, 12, 12),
        kind: PlannedKind.cardio,
      );
      final entry = cardioTodayEntry(t, upcoming: [saturday]) as CardioForLater;
      expect(entry.day.day, CalendarDay(2026, 12, 12));
      expect(entry.planned?.id, 'sat');
    });

    test('mostly in zones 4 and 5 counts as hard', () {
      final start = DateTime(2026, 12, 9, 7);
      final t = at(
        now,
        workouts: [cardioWorkout('run', start)],
        cardio: [
          run('run', start, zones: const [60, 120, 600, 900, 180]),
        ],
      );
      expect(t.cardio.single.isHard, isTrue);
    });
  });

  test('every set type but warm-ups counts toward the muscles', () {
    final warmOnly = Workout(
      id: 'w',
      startedAt: DateTime(2026, 12, 9, 7),
      completedAt: DateTime(2026, 12, 9, 7, 30),
      exercises: [
        WorkoutExercise(
          exerciseId: 'bench',
          sets: [
            LoggedSet(
              type: SetType.warmup,
              index: 0,
              loggedAt: DateTime(2026, 12, 9, 7, 5),
              weight: 40,
              reps: 10,
            ),
          ],
        ),
      ],
    );
    expect(at(now, workouts: [warmOnly]).trainedMuscles, isEmpty);
  });

  test('the exercise catalogue the tests use', () {
    expect(exercises['squat'], isA<Exercise>());
  });
}
