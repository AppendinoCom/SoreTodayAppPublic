import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/strength_load.dart';
import 'package:soretoday/domain/week_planner/week_actuals.dart';
import 'package:soretoday/domain/week_planner/week_edits.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';
import 'package:soretoday/domain/week_planner/week_progress.dart';

final monday = CalendarDay(2026, 12, 7);
final now = monday.at(9, 0);

PlannedSession item(
  String id,
  int weekday,
  PlannedKind kind, {
  int order = 0,
}) => PlannedSession(
  id: id,
  day: monday.addDays(weekday - 1),
  kind: kind,
  order: order,
  minutes: kind == PlannedKind.cardio ? 30 : 60,
  cardio: kind == PlannedKind.cardio
      ? const CardioItem(
          type: CardioSessionType.easy,
          modality: CardioModality.bike,
          zone: 2,
        )
      : null,
);

PlannedSession rest(CalendarDay day) =>
    PlannedSession(id: 'rest-${day.toIso()}', day: day, kind: PlannedKind.rest);

void main() {
  group('cardioBudget', () {
    CardioBudget budget(CardioPrefs prefs, {WeekKind? kind}) => cardioBudget(
      prefs: prefs,
      history: const [],
      now: now,
      available: modalitiesAt(null),
      weekKind: kind ?? WeekKind.normal,
    );

    test('getting stronger gets short easy sessions', () {
      final b = budget(defaultCardioPrefs(TrainingGoal.getStronger));
      expect(b.minutesLeft, 20);
      expect(b.hard, isNull);
      expect(b.afterLifting, isNull);
      expect(b.easy!.minutes, lessThanOrEqualTo(liftingFirstEasyMinutes));
      expect(b.easy!.zone, 2);
      expect(b.easy!.reason, PlanReason.zone2Support);
    });

    test('a first week of cardio is all easy zone 2', () {
      final b = budget(defaultCardioPrefs(TrainingGoal.loseFat));
      expect(b.hardCount, 0);
      expect(b.afterLifting!.zone, 2);
      expect(b.afterLifting!.afterLifting, isTrue);
      expect(b.easy!.reason, PlanReason.zone2Base);
    });

    test('a deload week has no hard session and a quarter less', () {
      const prefs = CardioPrefs(goal: TrainingGoal.loseFat, weeklyMinutes: 120);
      final deload = budget(prefs, kind: WeekKind.deload);
      expect(deload.hard, isNull);
      expect(deload.minutesLeft, 90);
      expect(deload.easy!.reason, PlanReason.easyWeek);
    });

    test('no cardio planned: nothing to hand out', () {
      const off = CardioPrefs(standalone: CardioShape(minutes: 30));
      expect(budget(off).minutesLeft, 0);
    });

    test('zones follow the type', () {
      expect(zoneOf(CardioSessionType.easy), 2);
      expect(zoneOf(CardioSessionType.recoveryWalk), 1);
      expect(zoneOf(CardioSessionType.hiit), 4);
    });
  });

  group('strength load', () {
    test('a routine of squats and curls reads as leg-heavy', () {
      const exercises = {
        'squat': Exercise(
          id: 'squat',
          name: 'Squat',
          primaryMuscles: ['Quads'],
        ),
        'curl': Exercise(id: 'curl', name: 'Curl', primaryMuscles: ['Biceps']),
      };
      const routine = Routine(
        id: 'r',
        name: 'Legs',
        slots: [
          Slot(
            id: 'a',
            exerciseId: 'squat',
            sets: [
              PlannedSet(type: SetType.warmup),
              PlannedSet(),
              PlannedSet(),
              PlannedSet(),
            ],
          ),
          Slot(id: 'b', exerciseId: 'curl', sets: [PlannedSet()]),
        ],
      );
      final load = loadOfRoutine(routine, exercises);
      expect(load.legHeavy, isTrue);
      expect(load.regions, {MuscleRegion.legs, MuscleRegion.arms});
      expect(focusOfLoad(load), WorkoutFocus.lower);
    });

    test('push and pull do not clash, full body clashes with all', () {
      final push = loadOfFocus(WorkoutFocus.push);
      final pull = loadOfFocus(WorkoutFocus.pull);
      expect(push.clashesWith(pull), isFalse);
      expect(loadOfFocus(WorkoutFocus.fullBody).clashesWith(pull), isTrue);
    });
  });

  group('edits', () {
    final week = [
      item('a', 1, PlannedKind.strength),
      item('b', 2, PlannedKind.cardio),
      item('c', 3, PlannedKind.strength),
    ];
    final wednesday = monday.addDays(2);

    test('moves an item to a later day, after what is there', () {
      final moved = moveSession(week, 'b', wednesday, monday);
      final b = moved.singleWhere((s) => s.id == 'b');
      expect(b.day, wednesday);
      expect(b.order, 1);
    });

    test('never into the past or out of the week', () {
      expect(moveSession(week, 'c', monday, wednesday), same(week));
      expect(moveSession(week, 'a', monday.addDays(7), monday), same(week));
    });

    test('swaps two days', () {
      final swapped = swapDays(week, monday, wednesday, monday);
      expect(swapped.singleWhere((s) => s.id == 'a').day, wednesday);
      expect(swapped.singleWhere((s) => s.id == 'c').day, monday);
    });

    test('rest days fill empty days from today and leave busy ones', () {
      final thursday = monday.addDays(3);
      final edited = withRestDays(
        [...removeSession(week, 'c'), rest(monday.addDays(1))],
        today: monday,
        busy: {thursday},
        restOn: rest,
      );
      final rests = {
        for (final s in edited)
          if (s.isRest) s.day.weekday,
      };
      // Tuesday has cardio now, Thursday was trained.
      expect(rests, {3, 5, 6, 7});
    });

    test('an added item goes last on its day', () {
      final added = addSession(week, item('d', 1, PlannedKind.cardio));
      expect(sessionsOn(added, monday).last.id, 'd');
      expect(sessionsOn(added, monday).last.order, 1);
    });
  });

  group('progress', () {
    test('done, missed, today and upcoming', () {
      final wednesday = monday.addDays(2);
      final actuals = {
        monday: DayActual(
          day: monday,
          strength: loadOfFocus(WorkoutFocus.fullBody),
          workSets: 12,
        ),
      };
      PlannedStatus of(PlannedSession s) =>
          statusOf(s, today: wednesday, actual: actuals[s.day]);
      expect(of(item('a', 1, PlannedKind.strength)), PlannedStatus.done);
      expect(of(item('b', 2, PlannedKind.cardio)), PlannedStatus.missed);
      expect(of(item('c', 3, PlannedKind.strength)), PlannedStatus.today);
      expect(of(item('d', 5, PlannedKind.cardio)), PlannedStatus.upcoming);
      expect(of(rest(monday.addDays(1))), PlannedStatus.done);
    });

    test('a session started from the plan is done', () {
      final linked = item('a', 3, PlannedKind.cardio).copyWith(workoutId: 'w1');
      expect(
        statusOf(linked, today: monday.addDays(2), startedIds: {'w1'}),
        PlannedStatus.done,
      );
    });

    test('totals count the plan against what was done', () {
      final plan = [
        item('a', 1, PlannedKind.strength),
        item('b', 2, PlannedKind.cardio),
        item('c', 4, PlannedKind.cardio),
      ];
      final totals = weekTotals(plan, {
        monday: DayActual(
          day: monday,
          strength: StrengthLoad.none,
          workSets: 15,
        ),
        monday.addDays(1): DayActual(
          day: monday.addDays(1),
          cardioSessions: 1,
          cardioMinutes: 32,
          zoneSeconds: const [0, 1800, 120, 0, 0],
        ),
      });
      expect(totals.sessionsPlanned, 3);
      expect(totals.sessionsDone, 2);
      expect(totals.workSets, 15);
      expect(totals.cardioMinutesPlanned, 60);
      expect(totals.cardioMinutesDone, 32);
      expect(totals.zone2MinutesPlanned, 60);
      expect(totals.zoneMinutesDone, [0, 30, 2, 0, 0]);
    });
  });

  group('blocks after lifting', () {
    PlannedSession block(int weekday, int minutes) => PlannedSession(
      id: 'block$weekday',
      day: monday.addDays(weekday - 1),
      kind: PlannedKind.cardio,
      minutes: minutes,
      cardio: const CardioItem(
        type: CardioSessionType.easy,
        modality: CardioModality.bike,
        zone: 2,
        afterLifting: true,
      ),
    );

    test('a block is done by the minutes after lifting, not as a session', () {
      final wednesday = monday.addDays(2);
      PlannedStatus of(int minutes) => statusOf(
        block(1, 15),
        today: wednesday,
        actual: DayActual(
          day: monday,
          strength: StrengthLoad.none,
          workSets: 12,
          afterLiftingMinutes: minutes,
        ),
      );
      expect(of(12), PlannedStatus.done);
      expect(of(3), PlannedStatus.missed);
    });

    test('the block shows on its lifting day, not as an item of its own', () {
      final day = [item('lift', 1, PlannedKind.strength), block(1, 12)];
      expect(blockMinutesOf(day), 12);
      expect(withoutBlocks(day).map((s) => s.id), ['lift']);
      // Without lifting the block stays an item.
      expect(blockMinutesOf([block(2, 12)]), isNull);
      expect(withoutBlocks([block(2, 12)]), hasLength(1));
    });

    test('totals count minutes against the weekly target', () {
      final plan = [
        item('a', 1, PlannedKind.strength),
        block(1, 15),
        item('b', 3, PlannedKind.cardio),
      ];
      final totals = weekTotals(plan, {
        monday: DayActual(
          day: monday,
          strength: StrengthLoad.none,
          workSets: 10,
          cardioMinutes: 12,
          afterLiftingMinutes: 12,
        ),
      }, cardioTarget: 90);
      expect(totals.cardioPlanned, 1, reason: 'a block is not a session');
      expect(totals.cardioMinutesDone, 12);
      expect(totals.cardioMinutesGoal, 90);
    });
  });

  test('a planned session survives its stored form', () {
    final session = PlannedSession(
      id: 'x',
      day: monday,
      kind: PlannedKind.strength,
      order: 1,
      title: 'Upper',
      minutes: 55,
      reason: PlanReason.programNext,
      strength: const StrengthPlan(
        source: StrengthSource.program,
        programId: 'p',
        weekNumber: 2,
        dayId: 'd',
        easyWeek: WeekKind.deload,
        legHeavy: true,
      ),
      workoutId: 'w',
    );
    final back = PlannedSession.fromRow(
      id: 'x',
      day: monday,
      kind: PlannedKind.strength,
      order: 1,
      document: session.toDocument(),
    );
    expect(back.toDocument(), session.toDocument());
    expect(back.strength!.easyWeek, WeekKind.deload);
  });
}
