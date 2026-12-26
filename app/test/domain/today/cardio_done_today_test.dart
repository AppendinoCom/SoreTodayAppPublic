import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/today/cardio_today.dart';
import 'package:soretoday/domain/today/today_training.dart';

import 'today_builders.dart' as builders;

/// A cardio session started from the Cardio screen's start sheet (Just go,
/// a goal or guided) and finished counts as today's cardio, however short
/// or easy: Today's card, the Workouts tile and the Cardio screen agree.
void main() {
  // Thursday 10 December 2026, evening.
  final now = DateTime(2026, 12, 10, 19);
  final start = DateTime(2026, 12, 10, 7);
  final elliptical = cardioExerciseId(CardioModality.elliptical);
  final exercises = {
    ...builders.exercises,
    elliptical: Exercise(
      id: elliptical,
      name: 'Elliptical',
      primaryMuscles: const ['Cardio'],
      libraryId: elliptical.substring('lib.'.length),
      inputMode: SetInputMode.distance,
    ),
  };

  /// [session] as the start sheet stores it, finished: every planned
  /// part logged for its planned time, else for [seconds].
  Workout finished(CardioSession session, {int seconds = 15 * 60}) {
    final plan = cardioRoutine(
      session,
      id: 'cardio-1',
      name: 'Elliptical',
      exerciseId: elliptical,
    );
    final slot = plan.slots.single;
    var at = start;
    final sets = <LoggedSet>[
      for (final (i, segment) in session.segments.indexed)
        LoggedSet(
          type: SetType.working,
          index: i,
          loggedAt: at = at.add(Duration(seconds: segment.seconds ?? seconds)),
          seconds: segment.seconds ?? seconds,
        ),
    ];
    return Workout(
      id: 'w1',
      startedAt: start,
      completedAt: at,
      plan: plan,
      routineId: plan.id,
      name: 'Elliptical',
      exercises: [
        WorkoutExercise(exerciseId: elliptical, slotId: slot.id, sets: sets),
      ],
    );
  }

  CardioTodayEntry entryAfter(Workout workout) {
    final training = todayTraining(
      now: now,
      workouts: [workout],
      exercises: exercises,
      cardio: cardioActivities([workout], exercises),
    );
    expect(training.cardio, hasLength(1));
    return cardioTodayEntry(training, cardioLeft: 2);
  }

  void expectDone(CardioTodayEntry entry) {
    expect(entry, isA<CardioForLater>());
    expect(entry.advice.forToday, isFalse);
    expect(entry.advice.why, AdviceWhy.doneToday);
    expect(entry.day.isTomorrow, isTrue);
  }

  test('Just go: 15 minutes on the elliptical is today\'s cardio', () {
    final session = freeCardioSession(
      CardioModality.elliptical,
      const SessionGoal.open(),
    );
    expectDone(entryAfter(finished(session)));
  });

  test('a goal of 15 minutes, reached, is today\'s cardio', () {
    final session = freeCardioSession(
      CardioModality.elliptical,
      const SessionGoal.time(900),
    );
    expectDone(entryAfter(finished(session)));
  });

  test('a guided Fat burn of 15 minutes is today\'s cardio', () {
    final session = buildGuidedSession(
      GuidedIntent.fatBurn,
      CardioModality.elliptical,
      minutes: 15,
    );
    expectDone(entryAfter(finished(session)));
  });

  test('an easy 30 minute ride of its own counts too', () {
    final session = freeCardioSession(
      CardioModality.elliptical,
      const SessionGoal.open(),
    );
    expectDone(entryAfter(finished(session, seconds: 30 * 60)));
  });

  test('a few warm-up minutes inside a lifting workout do not count', () {
    final lift = builders.lifting('lift', start);
    final withBlock = Workout(
      id: lift.id,
      startedAt: lift.startedAt,
      completedAt: lift.completedAt,
      exercises: [
        ...lift.exercises,
        WorkoutExercise(
          exerciseId: elliptical,
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: start.add(const Duration(minutes: 55)),
              seconds: 300,
            ),
          ],
        ),
      ],
    );
    final training = todayTraining(
      now: now,
      workouts: [withBlock],
      exercises: exercises,
      cardio: cardioActivities([withBlock], exercises),
    );
    expect(training.cardio.single.countsAsCardio, isFalse);
    final entry = cardioTodayEntry(training);
    expect(entry.advice.why, AdviceWhy.trainedToday);
  });

  test('a block after lifting of 8 minutes or more counts', () {
    final lift = builders.lifting('lift', start);
    final withBlock = Workout(
      id: lift.id,
      startedAt: lift.startedAt,
      completedAt: lift.completedAt,
      exercises: [
        ...lift.exercises,
        WorkoutExercise(
          exerciseId: elliptical,
          sets: [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: start.add(const Duration(minutes: 55)),
              seconds: 720,
            ),
          ],
        ),
      ],
    );
    final training = todayTraining(
      now: now,
      workouts: [withBlock],
      exercises: exercises,
      cardio: cardioActivities([withBlock], exercises),
    );
    expect(training.cardio.single.countsAsCardio, isTrue);
  });
}
