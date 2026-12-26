import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/ahead_plan.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/lighter_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/program_proposals.dart';
import 'package:soretoday/domain/week_planner/strength_load.dart';

/// Monday 7 December 2026.
final monday = CalendarDay(2026, 12, 7);

ProgramSlot slot(int weekday, String title, {bool trained = false}) =>
    ProgramSlot(
      day: monday.addDays(weekday - 1),
      dayId: title.toLowerCase(),
      title: title,
      load: loadOfFocus(
        title == 'Lower' ? WorkoutFocus.lower : WorkoutFocus.upper,
      ),
      trained: trained,
    );

PlannedSession activity(
  CalendarDay day, {
  ActivityType type = ActivityType.ride,
  ActivityImportance importance = ActivityImportance.key,
  double? km,
  int? minutes = 90,
  Map<String, ProposalAnswer> answers = const {},
}) => PlannedSession.ofActivity(
  id: 'a-${day.toIso()}',
  day: day,
  minutes: minutes,
  activity: ActivityPlan(
    type: type,
    distanceKm: km,
    importance: importance,
    answers: answers,
  ),
);

void main() {
  final wednesday = monday.addDays(2);
  final program = [slot(2, 'Lower'), slot(4, 'Upper'), slot(6, 'Lower')];

  group('a key ride on Wednesday with legs on Tuesday', () {
    test('proposes to swap Tuesday legs with Thursday upper', () {
      final proposal = proposalFor(
        today: monday,
        slots: program,
        activities: [activity(wednesday)],
      )!;
      expect(proposal.kind, ProposalKind.swap);
      expect(proposal.slot.title, 'Lower');
      expect(proposal.slot.day, monday.addDays(1));
      expect(proposal.swapWith, monday.addDays(3));
      expect(proposal.other!.title, 'Upper');
      expect(proposal.part, ProtectedPart.legs);
      expect(proposal.key, 'day:2026-12-08');
    });

    test('a routine ride proposes nothing', () {
      expect(
        proposalFor(
          today: monday,
          slots: program,
          activities: [
            activity(wednesday, importance: ActivityImportance.routine),
          ],
        ),
        isNull,
      );
    });

    test('accepted or declined, it is not offered again', () {
      for (final answer in ProposalAnswer.values) {
        expect(
          proposalFor(
            today: monday,
            slots: program,
            activities: [
              activity(wednesday, answers: {'day:2026-12-08': answer}),
            ],
          ),
          isNull,
          reason: answer.name,
        );
      }
    });

    test('once swapped (the day moves) nothing conflicts any more', () {
      final swapped = [slot(2, 'Upper'), slot(4, 'Lower'), slot(6, 'Lower')];
      expect(
        proposalFor(
          today: monday,
          slots: swapped,
          activities: [activity(wednesday)],
        ),
        isNull,
      );
    });

    test('without a day to swap with, a milder day is proposed', () {
      final saturday = monday.addDays(5);
      final sunday = monday.addDays(6);
      final proposal = proposalFor(
        today: saturday,
        slots: [slot(2, 'Upper', trained: true), slot(6, 'Lower')],
        activities: [activity(sunday)],
      )!;
      expect(proposal.kind, ProposalKind.milder);
      expect(proposal.slot.day, saturday);
      expect(lighterFor(proposal.activity, saturday)!.part, ProtectedPart.legs);
    });

    test('a swim protects the upper body instead', () {
      final proposal = proposalFor(
        today: monday,
        slots: program,
        activities: [
          activity(monday.addDays(4), type: ActivityType.swim, minutes: 60),
        ],
      )!;
      expect(proposal.part, ProtectedPart.upper);
      expect(proposal.slot.title, 'Upper');
    });
  });

  group('a race in ten days', () {
    final race = activity(
      monday.addDays(10),
      type: ActivityType.run,
      km: 21,
      minutes: null,
      importance: ActivityImportance.race,
    );

    test('takes 40 % off the sets two weeks out and 60 % in the last', () {
      expect(taperShare(15), 1);
      expect(taperShare(10), 0.6);
      expect(taperShare(8), 0.6);
      expect(taperShare(7), 0.4);
      expect(taperShare(1), 0.4);
    });

    test('proposes a lighter program day, weights kept', () {
      final proposals = proposalsFor(
        today: monday,
        slots: program,
        activities: [race],
      );
      expect(proposals.map((p) => p.kind), everyElement(ProposalKind.taper));
      expect(proposals.first.slot.day, monday.addDays(1));
      expect(proposals.first.share, 0.6);
      expect(proposals.last.share, 0.4, reason: 'Saturday is 4 days out');
    });

    test("cuts Smart's sets by the same share and says so", () {
      final taper = taperFor([race], monday)!;
      expect(taper.share, 0.6);
      final ahead = AheadAdjustment.none.tapered(taper.race, taper.share);
      expect(ahead.changesAnything, isTrue);
      expect(ahead.setsFor(Muscle.chest, 3, leading: true), 2);
      expect(ahead.setsFor(Muscle.chest, 4, leading: true), 2);
      expect(ahead.setsFor(Muscle.chest, 1, leading: true), 1);
    });

    test('takes the sets out of the program day it was accepted for', () {
      const day = Routine(
        id: 'lower',
        name: 'Lower',
        slots: [
          Slot(
            id: 's1',
            exerciseId: 'squat',
            sets: [
              PlannedSet(type: SetType.warmup),
              PlannedSet(),
              PlannedSet(),
              PlannedSet(),
            ],
          ),
          Slot(
            id: 's2',
            exerciseId: 'curl',
            sets: [PlannedSet(), PlannedSet()],
          ),
        ],
      );
      const exercises = {
        'squat': Exercise(
          id: 'squat',
          name: 'Squat',
          primaryMuscles: [Muscle.quads],
        ),
        'curl': Exercise(
          id: 'curl',
          name: 'Curl',
          primaryMuscles: [Muscle.biceps],
        ),
      };
      final taper = lighterRemovals(day, exercises, const Lighter.taper(0.6));
      expect(taper['s1']!.removed, [2], reason: '3 sets keep 2');
      expect(taper['s2']!.removed, [1], reason: '2 sets keep 1');
      final milder = lighterRemovals(
        day,
        exercises,
        const Lighter.milder(ProtectedPart.legs),
      );
      expect(milder.keys, ['s1']);
      expect(milder['s1']!.removed, [2]);
    });
  });

  group('Smart with a key activity ahead', () {
    test('a 15 km run tomorrow spares the legs much', () {
      final run = activity(
        monday.addDays(1),
        type: ActivityType.run,
        km: 15,
        minutes: null,
        importance: ActivityImportance.routine,
      );
      final ahead = aheadOf([run], monday);
      expect(ahead.spared, SparedPart.legs);
      expect(ahead.legs, greaterThanOrEqualTo(muchLighterFrom));
      expect(ahead.because, run);
    });

    test('an easy key ride in two days still keeps legs light', () {
      final ride = activity(
        monday.addDays(2),
        minutes: 45,
        importance: ActivityImportance.key,
      );
      final routine = activity(
        monday.addDays(2),
        minutes: 45,
        importance: ActivityImportance.routine,
      );
      expect(aheadOf([routine], monday).legs, lessThan(lighterFrom));
      expect(aheadOf([ride], monday).legs, muchLighterFrom);
      expect(aheadOf([ride], monday).spared, SparedPart.legs);
    });
  });
}
