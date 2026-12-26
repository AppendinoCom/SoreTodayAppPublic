import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/today/cardio_today.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'today_builders.dart';

/// Easy-only cardio on a day answered *Go lighter* for Readiness
/// (READINESS_PLAN.md §11.5): the level goes into `domain/today` as an
/// argument, never read from a provider there.
void main() {
  // Wednesday 9 December 2026, evening.
  final wednesday = DateTime(2026, 12, 9, 19);
  const lighter = ReadinessEase.lighter;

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

  TodayTraining hardRun(DateTime now) {
    final start = DateTime(now.year, now.month, now.day, 7);
    return at(
      now,
      workouts: [cardioWorkout('hk', start, minutes: 31)],
      cardio: [run('hk', start, hard: true, minutes: 31)],
      imported: {'hk'},
    );
  }

  test('planned cardio on a lighter day is easy only, for Readiness', () {
    final a = cardioAdvice(at(wednesday), plannedToday: 1, readiness: lighter);
    expect(a.forToday, isTrue);
    expect(a.easyOnly, isTrue);
    expect(a.forReadiness, isTrue);
  });

  test('nothing done yet on a lighter day: today, easy only', () {
    final a = cardioAdvice(at(wednesday), readiness: lighter);
    expect(a.why, AdviceWhy.nothingYet);
    expect(a.easyOnly, isTrue);
    expect(a.forReadiness, isTrue);
  });

  test('as planned and hold change nothing', () {
    for (final ease in [ReadinessEase.none, ReadinessEase.hold]) {
      final a = cardioAdvice(at(wednesday), plannedToday: 1, readiness: ease);
      expect(a.easyOnly, isFalse, reason: ease.name);
      expect(a.forReadiness, isFalse, reason: ease.name);
    }
  });

  test('after a hard session the session is the reason, not Readiness', () {
    final a = cardioAdvice(
      hardRun(wednesday),
      plannedToday: 1,
      readiness: lighter,
    );
    expect(a.easyOnly, isTrue);
    expect(a.forReadiness, isFalse);
  });

  test('more cardio once today is covered: easy only, for Readiness', () {
    final start = DateTime(2026, 12, 9, 7);
    final easyRun = at(
      wednesday,
      workouts: [cardioWorkout('hk', start, minutes: 31)],
      cardio: [run('hk', start, minutes: 31)],
      imported: {'hk'},
    );
    final entry = cardioTodayEntry(easyRun, readiness: lighter);
    expect(entry, isA<CardioForLater>());
    final later = entry as CardioForLater;
    expect(later.easyOnly, isTrue);
    expect(later.forReadiness, isTrue);
    expect((cardioTodayEntry(easyRun) as CardioForLater).easyOnly, isFalse);
  });
}
