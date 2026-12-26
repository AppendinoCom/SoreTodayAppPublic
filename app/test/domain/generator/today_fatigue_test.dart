import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/generator/smart_workout.dart';
import 'package:soretoday/domain/generator/today_fatigue.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import 'smart_support.dart';

final today = CalendarDay.of(now);

TodayTraining after(
  CardioModality modality, {
  int minutes = 31,
  num meters = 5200,
  bool hard = false,
}) => TodayTraining(
  day: today,
  cardio: [
    DoneCardio(
      workoutId: 'c',
      modality: modality,
      at: now.subtract(const Duration(hours: 8)),
      seconds: minutes * 60,
      meters: meters,
      isHard: hard,
    ),
  ],
);

int legSets(SmartWorkout workout) => [
  for (final (i, slot) in workout.routine.slots.indexed)
    if (muscleRegionOf(workout.picks[i].muscle) == MuscleRegion.legs)
      slot.sets.where((s) => s.type == SetType.working).length,
].fold(0, (a, b) => a + b);

void main() {
  group('withToday', () {
    test('nothing done changes nothing', () {
      final ahead = withToday(AheadAdjustment.none, TodayTraining(day: today));
      expect(ahead.changesAnything, isFalse);
    });

    test('a hard run spares the legs and drops the cardio block', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.outdoorRun, hard: true),
      );
      expect(ahead.legs, greaterThanOrEqualTo(lighterFrom));
      expect(ahead.legs, lessThan(muchLighterFrom));
      expect(ahead.cardio, CardioBlockChoice.none);
      expect(ahead.spared, SparedPart.legs);
      expect(ahead.today?.workoutId, 'c');
      expect(ahead.because, isNull);
    });

    test('a hard 45-minute run spares the legs much', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.outdoorRun, minutes: 45, meters: 9000, hard: true),
      );
      expect(ahead.legs, greaterThanOrEqualTo(muchLighterFrom));
    });

    test('a long easy run spares the legs', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.outdoorRun, minutes: 70, meters: 12500),
      );
      expect(ahead.legs, greaterThanOrEqualTo(lighterFrom));
      expect(ahead.spared, SparedPart.legs);
    });

    test('an easy 5 km run leaves out only the cardio block', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.outdoorRun),
      );
      expect(ahead.legs, lessThan(lighterFrom));
      expect(ahead.cardio, CardioBlockChoice.none);
      expect(ahead.spared, isNull);
      expect(ahead.today?.workoutId, 'c');
      expect(ahead.changesAnything, isTrue);
    });

    test('an easy walk changes nothing', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.walk, minutes: 30, meters: 2500),
      );
      expect(ahead.changesAnything, isFalse);
      expect(ahead.today, isNull);
    });

    test('a hard swim spares the upper body', () {
      final ahead = withToday(
        AheadAdjustment.none,
        after(CardioModality.swim, hard: true, meters: 2000, minutes: 45),
      );
      expect(ahead.spared, SparedPart.upper);
      expect(ahead.upper, greaterThanOrEqualTo(lighterFrom));
    });

    test('a heavier plan tomorrow stays the reason', () {
      final plan = PlannedSession.ofActivity(
        id: 'race',
        day: today.addDays(1),
        minutes: 100,
        activity: const ActivityPlan(
          type: ActivityType.run,
          distanceKm: 21,
          effort: Effort.hard,
        ),
      );
      final ahead = withToday(
        aheadOf([plan], today),
        after(CardioModality.outdoorRun),
      );
      expect(ahead.because?.id, 'race');
      expect(ahead.today, isNull);
      expect(ahead.cardio, CardioBlockChoice.none);
    });
  });

  test('hard run then Smart: fewer leg sets and no cardio block', () {
    final usual = smart();
    final afterRun = smart(
      ahead: withToday(
        AheadAdjustment.none,
        after(CardioModality.outdoorRun, hard: true),
      ),
    );
    expect(legSets(usual), greaterThan(0));
    expect(legSets(afterRun), lessThan(legSets(usual)));
    expect(afterRun.conditioning, isNull);
  });

  test('sparedToday makes the muscles lifted today look spent', () {
    final fresh = RecoveryState.fresh(now);
    final spared = sparedToday(fresh, {Muscle.chest});
    expect(spared.freshnessOf(Muscle.chest), lessThan(0.2));
    expect(spared.freshnessOf(Muscle.lats), fresh.freshnessOf(Muscle.lats));
  });

  test('a second session today trains other muscles first', () {
    final first = smart();
    final trained = {for (final p in first.picks) p.muscle};
    final second = smart(
      recovery: sparedToday(RecoveryState.fresh(now), trained),
    );
    final again = {for (final p in second.picks) p.muscle};
    expect(again.intersection(trained).length, lessThan(trained.length));
  });
}
