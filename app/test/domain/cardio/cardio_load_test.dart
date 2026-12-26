import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_load.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_muscles.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/week_planner/activity_demand.dart';
import 'package:soretoday/domain/week_planner/activity_plan.dart';

import '../../support/workout_builders.dart';

CardioLoad _load(
  CardioModality modality, {
  int? minutes,
  double? km,
  int zone = 2,
  num climb = 0,
}) => cardioLoadOf(
  CardioDose(
    modality: modality,
    seconds: minutes == null ? null : minutes * 60,
    km: km,
    intensity: CardioIntensity.ofZone(zone),
    climbMeters: climb,
  ),
);

LoggedSet _set(int seconds, {num meters = 0, CardioMetrics? cardio}) =>
    LoggedSet(
      type: SetType.working,
      index: 0,
      loggedAt: DateTime(2026, 12, 1, 12),
      seconds: seconds,
      meters: meters,
      cardio: cardio,
    );

Exercise _cardio(String id, String libraryId) => Exercise(
  id: id,
  name: id,
  primaryMuscles: const [Muscle.cardio],
  libraryId: libraryId,
  inputMode: SetInputMode.distance,
);

void main() {
  group('muscle profile', () {
    test('every modality works some muscles, its own most', () {
      for (final modality in CardioModality.values) {
        final profile = cardioMuscleProfile(modality);
        expect(profile, isNotEmpty, reason: modality.name);
        expect(profile.values.every((w) => w > 0 && w <= 1), isTrue);
      }
      expect(
        cardioMuscleProfile(CardioModality.outdoorRun).keys,
        containsAll([
          Muscle.quads,
          Muscle.calves,
          Muscle.hamstrings,
          Muscle.glutes,
        ]),
      );
      expect(
        cardioMuscleProfile(CardioModality.rowing).keys,
        containsAll([Muscle.quads, Muscle.lats, Muscle.lowerBack]),
      );
      expect(
        cardioMuscleProfile(CardioModality.skiErg).keys,
        containsAll([Muscle.lats, Muscle.triceps, Muscle.abs]),
      );
    });

    test('the leg and upper-body loads come from the profile', () {
      expect(CardioModality.outdoorRun.legLoad, 1);
      expect(CardioModality.swim.legLoad, 0.1);
      expect(CardioModality.swim.upperLoad, 0.8);
      expect(CardioModality.outdoorRun.upperLoad, 0);
      expect(
        CardioModality.rowing.upperLoad,
        cardioMuscleProfile(CardioModality.rowing)[Muscle.lats],
      );
      for (final modality in CardioModality.values) {
        final legs = [
          for (final MapEntry(:key, :value) in cardioMuscleProfile(
            modality,
          ).entries)
            if (muscleRegionOf(key) == MuscleRegion.legs) value,
        ];
        expect(
          modality.legLoad,
          legs.fold(0.0, (a, b) => a > b ? a : b),
          reason: modality.name,
        );
      }
    });
  });

  group('load', () {
    test('grows with the time and with the intensity', () {
      final half = _load(CardioModality.outdoorRun, minutes: 30);
      final hour = _load(CardioModality.outdoorRun, minutes: 60);
      final hard = _load(CardioModality.outdoorRun, minutes: 30, zone: 4);
      expect(hour.sets, closeTo(2 * half.sets, 1e-9));
      expect(hard.sets, greaterThan(half.sets * 2));
      expect(half.sets, closeTo(30 * zoneWeights[1] / 12, 1e-9));
    });

    test('a run counts its distance at an easy pace when that is longer', () {
      final fast = _load(CardioModality.outdoorRun, minutes: 65, km: 15);
      final timed = _load(CardioModality.outdoorRun, minutes: 90);
      expect(fast.minutes, 90);
      expect(fast.sets, closeTo(timed.sets, 1e-9));
      final ride = _load(CardioModality.outdoorCycle, minutes: 40, km: 30);
      expect(ride.minutes, 40);
    });

    test('without a time the distance tells it, without either the usual '
        'length', () {
      expect(_load(CardioModality.swim, km: 2).minutes, 50);
      expect(
        _load(CardioModality.hike).minutes,
        usualMinutes(CardioModality.hike),
      );
    });

    test('one session tires a muscle six sets at most, four without '
        'impact', () {
      final run = _load(CardioModality.outdoorRun, minutes: 300, zone: 4);
      final ride = _load(CardioModality.outdoorCycle, minutes: 300, zone: 4);
      expect(run.muscles[Muscle.quads], maxCardioSets);
      expect(ride.muscles[Muscle.quads], maxLowImpactCardioSets);
      expect(run.legs, 1);
      expect(ride.legs, closeTo(4 / 6, 1e-9));
    });

    test('a climb adds to the quads of a hike', () {
      final flat = _load(CardioModality.hike, minutes: 90);
      final hills = _load(CardioModality.hike, minutes: 90, climb: 800);
      expect(
        hills.muscles[Muscle.quads]! - flat.muscles[Muscle.quads]!,
        closeTo(2, 1e-9),
      );
      expect(hills.muscles[Muscle.calves], flat.muscles[Muscle.calves]);
    });

    test('long is an hour easy or more; tiring is long or hard', () {
      expect(_load(CardioModality.outdoorRun, minutes: 60).isLong, isTrue);
      expect(_load(CardioModality.outdoorRun, minutes: 45).isTiring, isFalse);
      expect(
        _load(CardioModality.outdoorRun, minutes: 20, zone: 4).isTiring,
        isTrue,
      );
    });
  });

  group('intensity', () {
    test('heart-rate zones come first, then the effort, the plan, a '
        'moderate default', () {
      final zones = CardioIntensity.resolve(
        zoneSeconds: [0, 0, 0, 600, 0],
        effort: 2,
        plannedZone: 1,
      );
      expect(zones.source, IntensitySource.heartRate);
      expect(zones.weight, zoneWeights[3]);
      expect(zones.isHard, isTrue);
      final effort = CardioIntensity.resolve(
        zoneSeconds: [0, 0, 0, 0, 0],
        effort: 8,
        plannedZone: 1,
      );
      expect(effort.source, IntensitySource.effort);
      expect(effort.isHard, isTrue);
      final plan = CardioIntensity.resolve(
        parts: [(zone: 1, seconds: 300), (zone: 4, seconds: 300)],
      );
      expect(plan.source, IntensitySource.plan);
      expect(plan.weight, closeTo((zoneWeights[0] + zoneWeights[3]) / 2, 1e-9));
      expect(plan.isHard, isTrue);
      expect(CardioIntensity.resolve(), CardioIntensity.neutral);
      expect(CardioIntensity.neutral.weight, 1);
    });

    test('hard by zones from 40 % of the time in zones 4 and 5', () {
      expect(
        CardioIntensity.resolve(zoneSeconds: [0, 600, 0, 400, 0]).isHard,
        isTrue,
      );
      expect(
        CardioIntensity.resolve(zoneSeconds: [0, 700, 0, 300, 0]).isHard,
        isFalse,
      );
    });

    test('a planned kind of session reads as its zone', () {
      expect(CardioIntensity.ofType(CardioSessionType.easy).weight, 0.6);
      expect(
        CardioIntensity.ofType(CardioSessionType.intervals).isHard,
        isTrue,
      );
      expect(Effort.hard.zone, 4);
    });
  });

  test('a planned activity and the same session logged load alike', () {
    final planned = plannedActivityLoad(
      const ActivityPlan(type: ActivityType.run, effort: Effort.moderate),
      45,
    )!;
    final workout = workoutOn(DateTime(2026, 12, 1), {
      'run': [
        _set(45 * 60, meters: 7000, cardio: const CardioMetrics(effort: 6)),
      ],
    });
    final logged = cardioActivities(
      [workout],
      {'run': _cardio('run', '0685')},
    ).single.load;
    expect(logged.muscles, planned.muscles);
    expect(
      plannedActivityLoad(const ActivityPlan(type: ActivityType.strength), 60),
      isNull,
    );
  });

  test('imported zones make a session hard where the felt effort is '
      'unknown', () {
    final workout = workoutOn(DateTime(2026, 12, 1), {
      'run': [
        _set(
          3000,
          meters: 10000,
          cardio: const CardioMetrics(zoneSeconds: [60, 300, 1100, 1500, 40]),
        ),
      ],
    });
    final activity = cardioActivities(
      [workout],
      {'run': _cardio('run', '0685')},
    ).single;
    expect(activity.isHard, isTrue);
    expect(activity.load.intensity.source, IntensitySource.heartRate);
  });

  group('recovery', () {
    final exercises = {
      'run': _cardio('run', '0685'),
      'rower': _cardio('rower', 'cardio-rowing'),
      'press': const Exercise(
        id: 'press',
        name: 'Bench Press',
        primaryMuscles: [Muscle.chest],
      ),
    };
    final day = DateTime(2026, 12, 1);
    RecoveryState after(Map<String, List<LoggedSet>> sets) => recoveryOf(
      [workoutOn(day, sets)],
      exercises: exercises,
      now: DateTime(2026, 12, 1, 14),
    );

    test('a 15 km run tires far more than a 5-minute jog', () {
      final jog = after({
        'run': [_set(300, meters: 800)],
      });
      final long = after({
        'run': [_set(5400, meters: 15000)],
      });
      expect(jog.freshnessOf(Muscle.quads), greaterThan(0.9));
      expect(long.freshnessOf(Muscle.quads), lessThan(0.6));
    });

    test('a rower block after lifting counts by its time, not its sets', () {
      final short = after({
        'press': [loggedSet(80, 8)],
        'rower': [_set(600, meters: 2000)],
      });
      final split = after({
        'press': [loggedSet(80, 8)],
        'rower': [for (var i = 0; i < 4; i++) _set(150, meters: 500)],
      });
      final long = after({
        'press': [loggedSet(80, 8)],
        'rower': [_set(1800, meters: 6000)],
      });
      expect(
        split.freshnessOf(Muscle.lats),
        closeTo(short.freshnessOf(Muscle.lats), 1e-9),
      );
      expect(
        long.freshnessOf(Muscle.lats),
        lessThan(short.freshnessOf(Muscle.lats)),
      );
      expect(short.freshnessOf(Muscle.chest), lessThan(1));
    });
  });

  test('the planners call a session hard on the legs from half a muscle', () {
    expect(hardOnLegs, closeTo(4 / 6, 1e-9));
  });
}
