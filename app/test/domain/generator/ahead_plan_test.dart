import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/session_target.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import 'smart_support.dart';

final today = CalendarDay.of(now);

PlannedSession activity(
  ActivityType type, {
  int inDays = 1,
  double? km,
  int? minutes,
  Effort effort = Effort.moderate,
  bool skipped = false,
}) => PlannedSession.ofActivity(
  id: '$type-$inDays',
  day: today.addDays(inDays),
  minutes: minutes,
  activity: ActivityPlan(
    type: type,
    distanceKm: km,
    effort: effort,
    skipped: skipped,
  ),
);

PlannedSession legDay({int inDays = 1}) => PlannedSession(
  id: 'legs',
  day: today.addDays(inDays),
  kind: PlannedKind.strength,
  strength: const StrengthPlan(source: StrengthSource.smart, legHeavy: true),
);

int legSets(Iterable<(String, int)> picks) => [
  for (final (muscle, sets) in picks)
    if (muscleRegionOf(muscle) == MuscleRegion.legs) sets,
].fold(0, (a, b) => a + b);

void main() {
  group('aheadOf', () {
    test('a 10 km run tomorrow spares the legs much and drops the cardio '
        'block', () {
      final run = activity(ActivityType.run, km: 10);
      final ahead = aheadOf([run], today);
      // An hour at a moderate effort: five hard sets of the six at most.
      expect(ahead.legs, closeTo(5 / 6, 1e-9));
      expect(ahead.legs, greaterThanOrEqualTo(muchLighterFrom));
      expect(ahead.upper, 0);
      expect(ahead.cardio, CardioBlockChoice.none);
      expect(ahead.because, run);
      expect(ahead.spared, SparedPart.legs);
      expect(ahead.changesAnything, isTrue);
    });

    test('an easy 5 km run tomorrow changes nothing', () {
      final ahead = aheadOf([
        activity(ActivityType.run, km: 5, effort: Effort.easy),
      ], today);
      expect(ahead.changesAnything, isFalse);
      expect(ahead.because, isNull);
    });

    test('a hard leg day tomorrow keeps the cardio block easy', () {
      final ahead = aheadOf([legDay()], today);
      expect(ahead.legs, closeTo(0.8, 1e-9));
      expect(ahead.cardio, CardioBlockChoice.zone2);
    });

    test('the further off, the less it counts', () {
      final run = activity(ActivityType.run, km: 15, effort: Effort.hard);
      expect(aheadOf([run], today).legs, 1);
      final later = activity(
        ActivityType.run,
        km: 15,
        effort: Effort.hard,
        inDays: 2,
      );
      expect(aheadOf([later], today).legs, 0.5);
      expect(
        aheadOf([
          activity(ActivityType.run, km: 10, inDays: 3),
        ], today).changesAnything,
        isFalse,
      );
      expect(
        aheadOf([
          activity(ActivityType.run, km: 30, effort: Effort.hard, inDays: 4),
        ], today).changesAnything,
        isFalse,
      );
    });

    test('a swim spares the upper body, not the legs', () {
      final ahead = aheadOf([
        activity(ActivityType.swim, km: 3, effort: Effort.hard),
      ], today);
      expect(ahead.spared, SparedPart.upper);
      expect(ahead.upper, greaterThanOrEqualTo(lighterFrom));
      expect(ahead.legs, lessThan(lighterFrom));
      expect(ahead.cardio, isNull);
    });

    test('a rest day tomorrow allows a little more', () {
      final rest = activity(ActivityType.rest);
      final ahead = aheadOf([rest], today);
      expect(ahead.harder, isTrue);
      expect(ahead.because, rest);
      expect(ahead.setsFor(Muscle.chest, 3, leading: true), 4);
      expect(ahead.setsFor(Muscle.chest, 3, leading: false), 3);
    });

    test('a skipped plan is no plan', () {
      final ahead = aheadOf([
        activity(ActivityType.run, km: 20, effort: Effort.hard, skipped: true),
      ], today);
      expect(ahead.changesAnything, isFalse);
    });
  });

  group('a Smart workout with a run tomorrow', () {
    final ahead = aheadOf([activity(ActivityType.run, km: 10)], today);

    test('auto trains less of the legs than without it', () {
      final usual = smart();
      final lighter = smart(ahead: ahead);
      expect(lighter.ahead.because, isNotNull);
      // A full-body day: legs in it as usual, far less of them now.
      expect(legSets(_setsOf(usual)), greaterThan(0));
      expect(legSets(_setsOf(lighter)), lessThan(legSets(_setsOf(usual))));
      // What is shown is how fresh the legs really are.
      for (final t in lighter.target.targets) {
        expect(t.freshness, 1, reason: t.muscle);
      }
    });

    test('legs chosen by hand get two working sets each at most', () {
      final workout = smart(
        choice: const SplitSession(WorkoutFocus.legs),
        ahead: ahead,
      );
      for (final (muscle, sets) in _setsOf(workout)) {
        if (muscleRegionOf(muscle) == MuscleRegion.legs) {
          expect(sets, lessThanOrEqualTo(2), reason: muscle);
        }
      }
    });
  });
}

List<(String, int)> _setsOf(SmartWorkout workout) => [
  for (final (i, slot) in workout.routine.slots.indexed)
    (
      workout.picks[i].muscle,
      slot.sets.where((s) => s.type == SetType.working).length,
    ),
];
