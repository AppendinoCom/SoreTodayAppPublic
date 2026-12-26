import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/health/health_sync_rules.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/workout_builders.dart';

void main() {
  group('workout type', () {
    final names = {
      'squat': 'Back Squat',
      'run': 'Treadmill Run',
      'jog': 'Outdoor jog',
      'row': 'Rowing Machine',
      'sled': 'Sled push',
    };
    Workout of(List<String> ids) => workoutOn(DateTime(2026, 12, 5), {
      for (final id in ids) id: [loggedSet(null, null)],
    });

    test('any lifting makes a strength workout', () {
      expect(
        healthTypeOf(of(['squat', 'run']), cardioIds: {'run'}, names: names),
        HealthWorkoutType.strength,
      );
      expect(
        healthTypeOf(of([]), cardioIds: const {}, names: names),
        HealthWorkoutType.strength,
      );
    });

    test('cardio only takes the kind of its cardio', () {
      expect(
        healthTypeOf(
          of(['run', 'jog']),
          cardioIds: {'run', 'jog'},
          names: names,
        ),
        HealthWorkoutType.running,
      );
      expect(
        healthTypeOf(of(['row']), cardioIds: {'row'}, names: names),
        HealthWorkoutType.rowing,
      );
    });

    test('a cardio session is filed by its modality, not its name', () {
      HealthWorkoutType sessionOf(CardioModality modality, String name) =>
          healthTypeOf(
            of(['c']),
            cardioIds: {'c'},
            names: {'c': name},
            modalities: {'c': modality},
          );
      // "Erg" in its name would read as rowing.
      expect(
        sessionOf(CardioModality.skiErg, 'Ski Erg'),
        HealthWorkoutType.mixedCardio,
      );
      expect(
        sessionOf(CardioModality.airBike, 'Air Bike'),
        HealthWorkoutType.hiit,
      );
      expect(
        sessionOf(CardioModality.treadmill, 'Treadmill'),
        HealthWorkoutType.running,
      );
      expect(sessionOf(CardioModality.walk, 'Walk'), HealthWorkoutType.walking);
    });

    test('every cardio modality has a health type', () {
      final types = {
        for (final modality in CardioModality.values)
          modality: healthTypeOfModality(modality),
      };
      expect(types[CardioModality.outdoorRun], HealthWorkoutType.running);
      expect(types[CardioModality.rowing], HealthWorkoutType.rowing);
      expect(types[CardioModality.bike], HealthWorkoutType.cycling);
      expect(types[CardioModality.elliptical], HealthWorkoutType.elliptical);
      expect(types[CardioModality.stairClimber], HealthWorkoutType.stairs);
      expect(types[CardioModality.jumpRope], HealthWorkoutType.mixedCardio);
    });

    test('mixed or unknown cardio is mixed cardio', () {
      expect(
        healthTypeOf(
          of(['run', 'row']),
          cardioIds: {'run', 'row'},
          names: names,
        ),
        HealthWorkoutType.mixedCardio,
      );
      expect(
        healthTypeOf(of(['sled']), cardioIds: {'sled'}, names: names),
        HealthWorkoutType.mixedCardio,
      );
    });

    test('a skipped or empty exercise does not count', () {
      final workout = Workout(
        id: 'w',
        startedAt: DateTime(2026, 12, 5),
        exercises: [
          WorkoutExercise(exerciseId: 'run', sets: [loggedSet(null, null)]),
          const WorkoutExercise(exerciseId: 'squat', isSkipped: true),
          const WorkoutExercise(exerciseId: 'row'),
        ],
      );
      expect(
        healthTypeOf(workout, cardioIds: {'run'}, names: names),
        HealthWorkoutType.running,
      );
    });

    test('names say which cardio', () {
      expect(cardioTypeOfName('Stationary Bike'), HealthWorkoutType.cycling);
      expect(cardioTypeOfName('Incline Walk'), HealthWorkoutType.walking);
      expect(cardioTypeOfName('StairMaster'), HealthWorkoutType.stairs);
      expect(cardioTypeOfName('Elliptical'), HealthWorkoutType.elliptical);
      expect(cardioTypeOfName('Pool swim'), HealthWorkoutType.swimming);
      expect(cardioTypeOfName('Bench Press'), isNull);
    });
  });

  test('resting heart rate is the mean of each day', () {
    final byDay = restingHeartRateByDay([
      RestingHeartRate(DateTime(2026, 12, 4, 6), 50),
      RestingHeartRate(DateTime(2026, 12, 4, 20), 54),
      RestingHeartRate(DateTime(2026, 12, 5, 6), 49),
    ]);
    expect(byDay, {CalendarDay(2026, 12, 4): 52, CalendarDay(2026, 12, 5): 49});
  });

  test('sleep counts once per night, filed under the morning', () {
    final nights = sleepByNight([
      // Phone and watch both saw the same night: 23:00 to 07:00.
      SleepSpan(DateTime(2026, 12, 4, 23), DateTime(2026, 12, 5, 6)),
      SleepSpan(DateTime(2026, 12, 5, 1), DateTime(2026, 12, 5, 7)),
      // A nap in the afternoon of the 5th.
      SleepSpan(DateTime(2026, 12, 5, 14), DateTime(2026, 12, 5, 14, 30)),
      // Asleep before midnight only, ending at 23:30: the next morning.
      SleepSpan(DateTime(2026, 12, 5, 22), DateTime(2026, 12, 5, 23, 30)),
      SleepSpan(DateTime(2026, 12, 6, 0), DateTime(2026, 12, 6, 6)),
      SleepSpan(DateTime(2026, 12, 6, 6), DateTime(2026, 12, 6, 5)),
    ]);
    expect(nights, {
      CalendarDay(2026, 12, 5): const Duration(hours: 8, minutes: 30),
      CalendarDay(2026, 12, 6): const Duration(hours: 7, minutes: 30),
    });
  });
}
