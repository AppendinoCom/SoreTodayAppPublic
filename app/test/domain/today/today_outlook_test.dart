import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Wednesday 9 December 2026.
final _wed = CalendarDay(2026, 12, 9);

const _days = [
  Routine(
    id: 'up',
    name: 'Upper',
    slots: [Slot(id: 'up.press', exerciseId: 'press')],
  ),
  Routine(
    id: 'lo',
    name: 'Lower',
    slots: [Slot(id: 'lo.squat', exerciseId: 'squat')],
  ),
];

/// Three weeks of upper, lower; trained Monday and Thursday when
/// [scheduled].
Program _program({bool scheduled = false}) => Program(
  id: 'p',
  name: 'P',
  days: _days,
  weeks: const [ProgramWeek(), ProgramWeek(), ProgramWeek()],
  schedule: scheduled
      ? const [
          ScheduleEntry(weekday: 1, dayId: 'up'),
          ScheduleEntry(weekday: 4, dayId: 'lo'),
        ]
      : const [],
);

Workout _workout(int week, String dayId, CalendarDay day, {bool done = true}) =>
    Workout(
      id: 'w$week$dayId',
      startedAt: day.at(10, 0),
      completedAt: done ? day.at(11, 0) : null,
      position: ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: week,
        dayId: dayId,
      ),
    );

RunProgress _progress(Program program, List<Workout> workouts) =>
    RunProgress(ProgramRun(cycle: 1, program: program), workouts);

const _upper = TodaySession(
  workoutId: 'w',
  title: 'Upper',
  kind: PlannedKind.strength,
  minutes: 52,
);

PlannedSession _item(
  String id,
  CalendarDay day,
  PlannedKind kind, {
  int order = 0,
}) => PlannedSession(id: id, day: day, kind: kind, order: order);

void main() {
  group('the planned week', () {
    final week = [
      _item('s', _wed, PlannedKind.strength),
      _item('c', _wed, PlannedKind.cardio, order: 1),
      _item('r', _wed.addDays(1), PlannedKind.rest),
      _item('n', _wed.addDays(2), PlannedKind.strength),
    ];
    TodayOutlook outlook(List<TodaySession> sessions) {
      final view = plannedWeekView(week, _wed, isMissed: (_) => false);
      return todayOutlook(
        today: _wed,
        sessions: sessions,
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
    }

    test('not started: today is planned, the next is no early start', () {
      final o = outlook(const []);
      expect(o.status, TodayStatus.planned);
      expect([for (final u in o.remaining) u.planned!.id], ['s', 'c']);
      expect(o.next!.canStartEarly, isFalse);
    });

    test('lifting done, cardio still planned: partly done', () {
      final o = outlook(const [_upper]);
      expect(o.status, TodayStatus.partlyDone);
      expect([for (final u in o.remaining) u.planned!.id], ['c']);
    });

    test('both done: done; the next is after a rest day, startable '
        'early', () {
      final o = outlook(const [
        _upper,
        TodaySession(workoutId: 'r', title: 'Run', kind: PlannedKind.cardio),
      ]);
      expect(o.status, TodayStatus.done);
      expect(o.todayClear, isTrue);
      final next = o.next!;
      expect(next.session.planned!.id, 'n');
      expect(next.daysAway, 2);
      expect(next.restDay, _wed.addDays(1));
      expect(next.canStartEarly, isTrue);
    });

    test('in progress wins over everything', () {
      final o = outlook(const [
        TodaySession(
          workoutId: 'w',
          title: 'Upper',
          kind: PlannedKind.strength,
          inProgress: true,
        ),
      ]);
      expect(o.status, TodayStatus.inProgress);
      expect(o.inProgress.single.workoutId, 'w');
      expect(o.next!.canStartEarly, isFalse);
    });

    test('a rest item today makes a rest day', () {
      final view = plannedWeekView(
        [
          _item('r', _wed, PlannedKind.rest),
          _item('t', _wed.addDays(1), PlannedKind.cardio),
        ],
        _wed,
        isMissed: (_) => false,
      );
      final o = todayOutlook(
        today: _wed,
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
      expect(o.status, TodayStatus.rest);
      expect(o.next!.daysAway, 1);
      expect(o.next!.restDay, isNull);
    });

    test('yesterday missed is said until today is trained', () {
      final view = plannedWeekView(
        [_item('y', _wed.addDays(-1), PlannedKind.strength)],
        _wed,
        isMissed: (_) => true,
      );
      expect(
        todayOutlook(
          today: _wed,
          missedYesterday: view.missedYesterday,
        ).missedYesterday,
        hasLength(1),
      );
      expect(
        todayOutlook(
          today: _wed,
          sessions: const [_upper],
          missedYesterday: view.missedYesterday,
        ).missedYesterday,
        isEmpty,
      );
    });
  });

  group('a program', () {
    test('without a calendar: done today, next "in your program"', () {
      final progress = _progress(_program(), [_workout(1, 'up', _wed)]);
      final view = programView(
        progress,
        _wed,
        trainedToday: true,
        trainedYesterday: false,
      );
      final o = todayOutlook(
        today: _wed,
        sessions: const [_upper],
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
      expect(o.status, TodayStatus.done);
      final next = o.next!;
      expect(next.isInSequence, isTrue);
      expect(next.daysAway, isNull);
      final spot = next.session.spot!;
      expect((spot.week, spot.dayNumber, spot.dayName), (1, 2, 'Lower'));
    });

    test('without a calendar, not trained: today is the next day', () {
      final progress = _progress(_program(), [
        _workout(1, 'up', _wed.addDays(-2)),
      ]);
      final view = programView(
        progress,
        _wed,
        trainedToday: false,
        trainedYesterday: false,
      );
      final o = todayOutlook(
        today: _wed,
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
      expect(o.status, TodayStatus.planned);
      expect(o.remaining.single.spot!.dayName, 'Lower');
      expect(o.next!.session.spot!.week, 2);
    });

    test('with a schedule: a free weekday is a rest day and the next day '
        'falls on its weekday', () {
      // Wednesday is no program day: Upper was Monday, Lower is Thursday.
      final progress = _progress(_program(scheduled: true), [
        _workout(1, 'up', _wed.addDays(-2)),
      ]);
      final view = programView(
        progress,
        _wed,
        trainedToday: false,
        trainedYesterday: false,
      );
      final o = todayOutlook(
        today: _wed,
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
      expect(o.status, TodayStatus.rest);
      expect(o.next!.session.day, _wed.addDays(1));
      expect(o.next!.session.spot!.dayName, 'Lower');
      expect(o.next!.canStartEarly, isTrue);
    });

    test('with a schedule: a program day missed yesterday', () {
      final thursday = _wed.addDays(1);
      final view = programView(
        _progress(_program(scheduled: true), [
          _workout(1, 'up', _wed.addDays(-2)),
        ]),
        thursday.addDays(1),
        trainedToday: false,
        trainedYesterday: false,
      );
      expect(view.missedYesterday.single.spot!.dayName, 'Lower');
    });
  });

  group('routines only', () {
    test('done today; the next routine day comes from the week', () {
      final view = routineWeekView(
        today: _wed,
        thisWeek: const ['a', null, 'b', null, 'a', null, null],
        standing: const {1: 'a', 3: 'b', 5: 'a'},
        names: const {'a': 'Push', 'b': 'Pull'},
        trainedYesterday: false,
      );
      final o = todayOutlook(
        today: _wed,
        sessions: const [_upper],
        plannedToday: view.today,
        upcoming: view.upcoming,
      );
      expect(o.status, TodayStatus.done);
      expect(o.next!.session.title, 'Push');
      expect(o.next!.daysAway, 2);
      expect(o.next!.restDay, _wed.addDays(1));
    });

    test('the week after follows the standing plan', () {
      final sunday = _wed.addDays(4);
      final view = routineWeekView(
        today: sunday,
        thisWeek: const [null, null, null, null, null, null, null],
        standing: const {1: 'a'},
        names: const {'a': 'Push'},
        trainedYesterday: false,
      );
      expect(view.upcoming.first.day, sunday.addDays(1));
    });
  });

  test('no plan at all: nothing planned and nothing next', () {
    final o = todayOutlook(today: _wed);
    expect(o.status, TodayStatus.nothingPlanned);
    expect(o.next, isNull);
  });
}
