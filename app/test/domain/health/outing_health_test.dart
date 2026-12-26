import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/health/plugin_health_store.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/health/health_sync_rules.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:health/health.dart';

import '../../support/workout_builders.dart';

void main() {
  test('swims, rides and hikes are filed as what they are', () {
    expect(
      healthTypeOfModality(CardioModality.swim),
      HealthWorkoutType.swimming,
    );
    expect(
      healthTypeOfModality(CardioModality.outdoorCycle),
      HealthWorkoutType.cycling,
    );
    expect(healthTypeOfModality(CardioModality.hike), HealthWorkoutType.hiking);
  });

  test('another activity is filed by the sport its name says', () {
    expect(sportTypeOfName('Sunday football'), HealthWorkoutType.soccer);
    expect(sportTypeOfName('Tennis'), HealthWorkoutType.tennis);
    expect(sportTypeOfName('Hot yoga'), HealthWorkoutType.yoga);
    expect(sportTypeOfName('Ski touring'), HealthWorkoutType.skiing);
    expect(sportTypeOfName('Climbing'), HealthWorkoutType.other);
    expect(sportTypeOfName(null), HealthWorkoutType.other);
  });

  test('a workout of another activity takes the workout name', () {
    final logged = workoutOn(DateTime(2026, 12, 5), {
      'other': [loggedSet(null, null)],
    });
    final workout = Workout(
      id: logged.id,
      startedAt: logged.startedAt,
      name: 'Tennis with Sam',
      exercises: logged.exercises,
    );
    expect(
      healthTypeOf(
        workout,
        cardioIds: {'other'},
        names: {'other': 'Other Activity'},
        modalities: {'other': CardioModality.other},
      ),
      HealthWorkoutType.tennis,
    );
  });

  test('a hike by name is a hike, not a walk', () {
    expect(cardioTypeOfName('Mountain hike'), HealthWorkoutType.hiking);
    expect(cardioTypeOfName('Incline walk'), HealthWorkoutType.walking);
  });

  test('the plugin gets a type both platforms know', () {
    expect(
      activityTypeOf(HealthWorkoutType.hiking),
      HealthWorkoutActivityType.HIKING,
    );
    expect(
      activityTypeOf(HealthWorkoutType.swimming),
      HealthWorkoutActivityType.SWIMMING,
    );
    expect(
      activityTypeOf(HealthWorkoutType.other),
      HealthWorkoutActivityType.OTHER,
    );
  });
}
