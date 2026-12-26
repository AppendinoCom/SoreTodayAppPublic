import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/recovery/muscle_load.dart';
import 'package:soretoday/domain/recovery/recovery.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/strength_load.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';

/// Monday 7 December 2026.
final monday = CalendarDay(2026, 12, 7);

CardioNeed easy([int minutes = 30]) => CardioNeed(
  type: CardioSessionType.easy,
  minutes: minutes,
  modality: CardioModality.bike,
  zone: 2,
  reason: PlanReason.zone2Base,
);

CardioNeed hard() => const CardioNeed(
  type: CardioSessionType.intervals,
  minutes: 30,
  modality: CardioModality.treadmill,
  zone: 4,
  reason: PlanReason.hardSession,
);

StrengthCandidate fixedLegs(int weekday) => StrengthCandidate(
  plan: const StrengthPlan(
    source: StrengthSource.routine,
    routineId: 'legs',
    legHeavy: true,
  ),
  load: loadOfFocus(WorkoutFocus.legs),
  minutes: 60,
  reason: PlanReason.routinePlan,
  title: 'Legs',
  weekday: weekday,
);

List<int> weekdaysOf(List<PlannedSession> week, PlannedKind kind) => [
  for (final s in week)
    if (s.kind == kind) s.day.weekday,
];

void main() {
  group('planWeek', () {
    test('three full-body days never fall on days in a row', () {
      const profile = TrainingProfile(daysPerWeek: 3);
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: profile,
          strength: smartCandidates(profile, doneSessions: 0),
          cardio: [easy(), easy()],
        ),
      );
      final lifting = weekdaysOf(week, PlannedKind.strength);
      expect(lifting, [1, 3, 5]);
      for (var i = 1; i < lifting.length; i++) {
        expect(lifting[i] - lifting[i - 1], greaterThan(1));
      }
      expect(weekdaysOf(week, PlannedKind.cardio), hasLength(2));
      expect(weekdaysOf(week, PlannedKind.rest), isNotEmpty);
      expect(week.every((s) => s.reason != null), isTrue);
      // Every day from today on has something, rest included.
      expect({for (final s in week) s.day}, hasLength(7));
    });

    test('an upper/lower split may train on days in a row', () {
      const profile = TrainingProfile(
        daysPerWeek: 4,
        split: SplitPreference.upperLower,
      );
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: profile,
          strength: smartCandidates(profile, doneSessions: 0),
          cardio: const [],
        ),
      );
      final lifting = [
        for (final s in week)
          if (s.kind == PlannedKind.strength) s,
      ];
      expect(lifting, hasLength(4));
      // Never two lower days in a row.
      for (var i = 1; i < lifting.length; i++) {
        final a = lifting[i - 1], b = lifting[i];
        if (b.day.weekday - a.day.weekday == 1) {
          expect(a.strength!.focus == b.strength!.focus, isFalse);
        }
      }
    });

    test('no hard cardio the day before or on a heavy leg day', () {
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(goal: TrainingGoal.loseFat),
          strength: [fixedLegs(4)],
          cardio: [hard(), easy()],
        ),
      );
      final hardDay = week.singleWhere((s) => s.cardio?.isHard ?? false);
      expect(hardDay.day.weekday, isNot(anyOf(3, 4)));
      expect(weekdaysOf(week, PlannedKind.strength), [4]);
    });

    test('two hard sessions are not on days in a row', () {
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(goal: TrainingGoal.loseFat),
          strength: const [],
          cardio: [hard(), hard()],
        ),
      );
      final days = [
        for (final s in week)
          if (s.cardio?.isHard ?? false) s.day.weekday,
      ];
      expect(days, hasLength(2));
      expect((days[1] - days[0]).abs(), greaterThan(1));
    });

    test('keeps a rest day unless the lifter chose none', () {
      const profile = TrainingProfile(daysPerWeek: 7);
      List<PlannedSession> plan(int rest) => planWeek(
        WeekPlannerInput(
          today: monday,
          profile: profile,
          settings: PlannerSettings(minRestDays: rest),
          strength: smartCandidates(profile, doneSessions: 0),
          cardio: [easy(), easy(), easy()],
        ),
      );
      final withRest = plan(1);
      expect(weekdaysOf(withRest, PlannedKind.strength), hasLength(6));
      expect(weekdaysOf(withRest, PlannedKind.rest), hasLength(1));
      final noRest = plan(0);
      expect(weekdaysOf(noRest, PlannedKind.strength), hasLength(7));
      expect(weekdaysOf(noRest, PlannedKind.rest), isEmpty);
    });

    test('easy cardio goes on free days first, then after lifting', () {
      const profile = TrainingProfile(daysPerWeek: 3);
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: profile,
          strength: smartCandidates(profile, doneSessions: 0),
          cardio: [easy(), easy(), easy(), easy()],
        ),
      );
      final cardioDays = weekdaysOf(week, PlannedKind.cardio).toSet();
      expect(cardioDays, hasLength(4));
      // Four free days, one kept for rest: one cardio after lifting.
      final both = cardioDays.intersection(
        weekdaysOf(week, PlannedKind.strength).toSet(),
      );
      expect(both, hasLength(1));
      expect(weekdaysOf(week, PlannedKind.rest), hasLength(1));
      // On a day with both, the lifting comes first.
      for (final day in both) {
        final items = week.where((s) => s.day.weekday == day).toList();
        expect(items.first.kind, PlannedKind.strength);
        expect(items.last.order, 1);
      }
    });

    test('plans only from today and counts what was done', () {
      final thursday = monday.addDays(3);
      const profile = TrainingProfile(daysPerWeek: 3);
      final week = planWeek(
        WeekPlannerInput(
          today: thursday,
          profile: profile,
          strength: smartCandidates(profile, doneSessions: 2),
          cardio: const [],
          done: [
            DoneDay(day: monday, strength: loadOfFocus(WorkoutFocus.fullBody)),
            DoneDay(
              day: monday.addDays(2),
              strength: loadOfFocus(WorkoutFocus.fullBody),
            ),
          ],
        ),
      );
      expect(week.every((s) => !s.day.isBefore(thursday)), isTrue);
      // Wednesday was full body: not Thursday.
      expect(weekdaysOf(week, PlannedKind.strength), [5]);
    });

    test('a day already trained today gets no rest day', () {
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(),
          strength: const [],
          cardio: const [],
          done: [DoneDay(day: monday, cardioCount: 1)],
        ),
      );
      expect(week.where((s) => s.day == monday), isEmpty);
    });

    test('leg day moves off today while the legs are tired', () {
      final recovery = _tiredLegs();
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(daysPerWeek: 1),
          strength: smartCandidates(
            const TrainingProfile(daysPerWeek: 1),
            doneSessions: 0,
          ),
          cardio: [hard()],
          recovery: recovery,
        ),
      );
      expect(weekdaysOf(week, PlannedKind.strength).single, isNot(1));
      final hardDay = week.singleWhere((s) => s.kind == PlannedKind.cardio);
      expect(hardDay.day.weekday, isNot(1));
    });

    test('a program day in an easy week reads as one', () {
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(),
          weekKind: WeekKind.deload,
          strength: const [
            StrengthCandidate(
              plan: StrengthPlan(
                source: StrengthSource.program,
                programId: 'p',
                weekNumber: 5,
                dayId: 'd1',
                easyWeek: WeekKind.deload,
              ),
              load: StrengthLoad({MuscleRegion.chest}),
              minutes: 60,
              reason: PlanReason.programNext,
              title: 'Push',
            ),
          ],
          cardio: const [],
        ),
      );
      final lifting = week.singleWhere((s) => s.kind == PlannedKind.strength);
      expect(lifting.reason, PlanReason.easyWeek);
      expect(lifting.isHard, isFalse);
      expect(lifting.title, 'Push');
    });

    test('rest days say why', () {
      final week = planWeek(
        WeekPlannerInput(
          today: monday,
          profile: const TrainingProfile(),
          strength: [fixedLegs(1)],
          cardio: const [],
        ),
      );
      final tuesday = week.singleWhere((s) => s.day == monday.addDays(1));
      expect(tuesday.reason, PlanReason.restAfterHard);
    });

    test('the same input gives the same week', () {
      WeekPlannerInput input() => WeekPlannerInput(
        today: monday,
        profile: const TrainingProfile(daysPerWeek: 4),
        strength: smartCandidates(
          const TrainingProfile(daysPerWeek: 4),
          doneSessions: 0,
        ),
        cardio: [hard(), easy(), easy()],
      );
      String text(List<PlannedSession> w) =>
          [for (final s in w) '${s.id} ${s.toDocument()}'].join('\n');
      expect(text(planWeek(input())), text(planWeek(input())));
    });
  });

  test('smartCandidates rotates the split from the days done', () {
    const profile = TrainingProfile(
      daysPerWeek: 4,
      split: SplitPreference.upperLower,
    );
    final left = smartCandidates(profile, doneSessions: 1);
    expect(
      [for (final c in left) c.plan.focus],
      [WorkoutFocus.lower, WorkoutFocus.upper, WorkoutFocus.lower],
    );
    expect(left.first.plan.legHeavy, isTrue);
  });
}

/// Legs at 30 %, everything else fresh.
RecoveryState _tiredLegs() => RecoveryState(monday.at(8, 0), {
  for (final muscle in recoveryMuscles)
    muscle: MuscleRecovery(
      muscle: muscle,
      freshness: muscleRegionOf(muscle) == MuscleRegion.legs ? 0.3 : 1,
    ),
});
