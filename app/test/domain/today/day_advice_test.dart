import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/today/day_advice.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import 'today_builders.dart';

void main() {
  // Wednesday 9 December 2026, evening: four days after today.
  final wednesday = DateTime(2026, 12, 9, 19);
  // Saturday 12 December 2026: one day after today.
  final saturday = DateTime(2026, 12, 12, 19);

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

  TodayTraining importedRun(
    DateTime now, {
    bool hard = false,
    int minutes = 31,
    CardioModality modality = CardioModality.outdoorRun,
  }) {
    final start = DateTime(now.year, now.month, now.day, 7);
    return at(
      now,
      workouts: [cardioWorkout('hk', start, minutes: minutes)],
      cardio: [
        run('hk', start, hard: hard, minutes: minutes, modality: modality),
      ],
      imported: {'hk'},
    );
  }

  TodayTraining lifted(DateTime now) => at(
    now,
    workouts: [lifting('lift', DateTime(now.year, now.month, now.day, 7))],
  );

  group('lifting today', () {
    test('nothing done: today', () {
      final a = strengthAdvice(at(wednesday));
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.nothingYet);
    });

    test('after lifting: tomorrow, said why', () {
      final a = strengthAdvice(lifted(wednesday));
      expect(a.forToday, isFalse);
      expect(a.day.isTomorrow, isTrue);
      expect(a.why, AdviceWhy.doneToday);
    });

    test('a run imported from Health covers today too', () {
      final a = strengthAdvice(importedRun(wednesday));
      expect(a.forToday, isFalse);
      expect(a.why, AdviceWhy.trainedToday);
    });

    test('a short walk does not', () {
      final a = strengthAdvice(
        importedRun(wednesday, minutes: 15, modality: CardioModality.walk),
      );
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.nothingYet);
    });

    test('lifting the plan still has today is shown, run or not', () {
      final a = strengthAdvice(importedRun(wednesday), plannedToday: 1);
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.plannedToday);
    });

    test('a second planned session today is shown after lifting', () {
      final a = strengthAdvice(lifted(wednesday), plannedToday: 1);
      expect(a.forToday, isTrue);
    });

    test('later: the plan\'s next lifting day', () {
      final friday = PlannedSession(
        id: 'fri',
        day: CalendarDay(2026, 12, 11),
        kind: PlannedKind.strength,
      );
      final a = strengthAdvice(lifted(wednesday), upcoming: [friday]);
      expect(a.day.day, CalendarDay(2026, 12, 11));
      expect(a.planned?.id, 'fri');
    });
  });

  group('cardio today', () {
    test('nothing done: today', () {
      final a = cardioAdvice(at(wednesday));
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.nothingYet);
    });

    test('a run imported from Health: not today, next tomorrow', () {
      final a = cardioAdvice(importedRun(wednesday), cardioLeft: 2);
      expect(a.forToday, isFalse);
      expect(a.why, AdviceWhy.doneToday);
      expect(a.day.isTomorrow, isTrue);
    });

    test('after lifting with no cardio planned: not today', () {
      final a = cardioAdvice(lifted(wednesday));
      expect(a.forToday, isFalse);
      expect(a.why, AdviceWhy.trainedToday);
    });

    test('cardio the plan has today after lifting is shown', () {
      final a = cardioAdvice(lifted(wednesday), plannedToday: 1);
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.plannedToday);
    });

    test('a week that cannot fit its cardio otherwise asks for today', () {
      // Saturday: two sessions left, one day after today.
      final a = cardioAdvice(lifted(saturday), cardioLeft: 2);
      expect(a.forToday, isTrue);
      expect(a.why, AdviceWhy.weekNeedsToday);
    });

    test('but never a second cardio session today', () {
      final a = cardioAdvice(importedRun(saturday), cardioLeft: 2);
      expect(a.forToday, isFalse);
      expect(a.why, AdviceWhy.doneToday);
    });

    test('planned cardio after a hard run is easy only', () {
      final a = cardioAdvice(
        importedRun(saturday, hard: true),
        plannedToday: 1,
      );
      expect(a.forToday, isTrue);
      expect(a.easyOnly, isTrue);
    });

    test('a week that still fits waits for tomorrow', () {
      final a = cardioAdvice(importedRun(wednesday), cardioLeft: 4);
      expect(a.forToday, isFalse);
    });
  });
}
