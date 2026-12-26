import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/today/today_hero_state.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Wednesday 9 December 2026.
final _wed = CalendarDay(2026, 12, 9);

const _upper = TodaySession(
  workoutId: 'u',
  title: 'Upper',
  kind: PlannedKind.strength,
  minutes: 52,
);

const _ride = TodaySession(
  workoutId: 'r',
  title: 'Ride',
  kind: PlannedKind.cardio,
  minutes: 45,
);

PlannedSession _item(String id, CalendarDay day, PlannedKind kind) =>
    PlannedSession(id: id, day: day, kind: kind);

/// Today's outlook from a planned week of [week] and today's [sessions].
TodayOutlook _planned(
  List<PlannedSession> week, {
  List<TodaySession> sessions = const [],
}) {
  final view = plannedWeekView(week, _wed, isMissed: (_) => false);
  return todayOutlook(
    today: _wed,
    sessions: sessions,
    plannedToday: view.today,
    upcoming: view.upcoming,
  );
}

TodayHeroState _hero(
  TodayOutlook outlook, {
  ProgramStanding program = ProgramStanding.none,
  bool hasTrained = true,
  bool proposal = false,
}) => todayHeroState(
  outlook: outlook,
  program: program,
  hasTrained: hasTrained,
  proposalPending: proposal,
);

/// Upper on Monday, Lower on Thursday when [scheduled]; three weeks.
RunProgress _program({bool scheduled = false}) => RunProgress(
  ProgramRun(
    cycle: 1,
    program: Program(
      id: 'p',
      name: 'P',
      days: const [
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
      ],
      weeks: const [ProgramWeek(), ProgramWeek(), ProgramWeek()],
      schedule: scheduled
          ? const [
              ScheduleEntry(weekday: 1, dayId: 'up'),
              ScheduleEntry(weekday: 4, dayId: 'lo'),
            ]
          : const [],
    ),
  ),
  [
    Workout(
      id: 'w1up',
      startedAt: _wed.addDays(-2).at(10, 0),
      completedAt: _wed.addDays(-2).at(11, 0),
      position: const ProgramPosition(
        programId: 'p',
        cycle: 1,
        weekNumber: 1,
        dayId: 'up',
      ),
    ),
  ],
);

TodayOutlook _ofView(PlanView view, {List<TodaySession> sessions = const []}) =>
    todayOutlook(
      today: _wed,
      sessions: sessions,
      plannedToday: view.today,
      upcoming: view.upcoming,
      missedYesterday: view.missedYesterday,
    );

void main() {
  group('in progress', () {
    test('wins over a plan, a proposal and the first run', () {
      final outlook = _planned(
        [_item('s', _wed, PlannedKind.strength)],
        sessions: [
          const TodaySession(
            workoutId: 'open',
            title: 'Upper',
            kind: PlannedKind.strength,
            inProgress: true,
          ),
        ],
      );
      final hero = _hero(outlook, hasTrained: false, proposal: true);
      expect(hero, isA<HeroInProgress>());
      expect((hero as HeroInProgress).session.workoutId, 'open');
      expect(hero.name, 'in_progress');
    });
  });

  group('first run', () {
    test('no workout ever, no program, nothing planned', () {
      final hero = _hero(todayOutlook(today: _wed), hasTrained: false);
      expect(hero, isA<HeroFirstRun>());
    });

    test('a program followed is no first run', () {
      final view = programView(
        _program(),
        _wed,
        trainedToday: false,
        trainedYesterday: false,
      );
      expect(
        _hero(
          _ofView(view),
          hasTrained: false,
          program: ProgramStanding.following,
        ),
        isA<HeroPlanned>(),
      );
    });

    test('a session planned for today comes first', () {
      final outlook = _planned([_item('s', _wed, PlannedKind.strength)]);
      expect(_hero(outlook, hasTrained: false), isA<HeroPlanned>());
    });
  });

  group('planned', () {
    test("the program's day, without a calendar", () {
      final view = programView(
        _program(),
        _wed,
        trainedToday: false,
        trainedYesterday: false,
      );
      final hero = _hero(
        _ofView(view),
        program: ProgramStanding.following,
      ) as HeroPlanned;
      expect(hero.main.spot!.dayName, 'Lower');
      expect(hero.alsoToday, isEmpty);
      expect(hero.proposalPending, isFalse);
      expect(hero.name, 'planned');
    });

    test('a proposal about today is a notice on the planned day', () {
      final view = programView(
        _program(),
        _wed,
        trainedToday: false,
        trainedYesterday: false,
      );
      final hero = _hero(
        _ofView(view),
        program: ProgramStanding.following,
        proposal: true,
      ) as HeroPlanned;
      expect(hero.proposalPending, isTrue);
      expect(hero.name, 'proposal');
    });

    test('a proposal waits behind a workout in progress', () {
      final outlook = _planned(
        [_item('s', _wed, PlannedKind.strength)],
        sessions: [
          const TodaySession(
            workoutId: 'open',
            title: 'Upper',
            kind: PlannedKind.strength,
            inProgress: true,
          ),
        ],
      );
      expect(_hero(outlook, proposal: true), isA<HeroInProgress>());
    });

    test('a cardio-only day: the cardio is what Start opens', () {
      final hero = _hero(
        _planned([_item('c', _wed, PlannedKind.cardio)]),
      ) as HeroPlanned;
      expect(hero.main.kind, PlannedKind.cardio);
      expect(hero.alsoToday, isEmpty);
    });

    test('lifting and cardio on one day: lifting first, cardio also', () {
      final hero = _hero(
        _planned([
          _item('c', _wed, PlannedKind.cardio),
          _item('s', _wed, PlannedKind.strength),
        ]),
      ) as HeroPlanned;
      expect(hero.main.planned!.id, 's');
      expect([for (final u in hero.alsoToday) u.planned!.id], ['c']);
    });

    test('part of today done: what is left, with what was done', () {
      final hero = _hero(
        _planned(
          [
            _item('s', _wed, PlannedKind.strength),
            _item('c', _wed, PlannedKind.cardio),
          ],
          sessions: const [_upper],
        ),
      ) as HeroPlanned;
      expect(hero.main.planned!.id, 'c');
      expect(hero.doneToday.single.workoutId, 'u');
    });

    test('a routine user with a weekday plan: today\'s routine', () {
      final view = routineWeekView(
        today: _wed,
        thisWeek: const ['a', null, 'b', null, 'a', null, null],
        standing: const {1: 'a', 3: 'b', 5: 'a'},
        names: const {'a': 'Push', 'b': 'Pull'},
        trainedYesterday: true,
      );
      final hero = _hero(_ofView(view)) as HeroPlanned;
      expect(hero.main.routineId, 'b');
      expect(hero.main.title, 'Pull');
    });

    test('a program day missed yesterday is carried along', () {
      final thursday = _wed.addDays(1);
      final view = programView(
        _program(scheduled: true),
        thursday.addDays(1),
        trainedToday: false,
        trainedYesterday: false,
      );
      final outlook = todayOutlook(
        today: thursday.addDays(1),
        plannedToday: [
          Upcoming(kind: PlannedKind.strength, day: thursday.addDays(1)),
        ],
        missedYesterday: view.missedYesterday,
      );
      final hero = _hero(outlook) as HeroPlanned;
      expect(hero.missedYesterday.single.spot!.dayName, 'Lower');
    });
  });

  group('paused and finished programs', () {
    test('paused with nothing else today: the way to resume', () {
      expect(
        _hero(todayOutlook(today: _wed), program: ProgramStanding.paused),
        isA<HeroProgramPaused>(),
      );
    });

    test('paused, but trained today: done', () {
      expect(
        _hero(
          todayOutlook(today: _wed, sessions: const [_upper]),
          program: ProgramStanding.paused,
        ),
        isA<HeroDone>(),
      );
    });

    test('paused, and the plan has a session today: planned', () {
      expect(
        _hero(
          _planned([_item('s', _wed, PlannedKind.strength)]),
          program: ProgramStanding.paused,
        ),
        isA<HeroPlanned>(),
      );
    });

    test('the cycle is finished: the way to the next', () {
      final hero = _hero(
        todayOutlook(today: _wed),
        program: ProgramStanding.cycleDone,
      );
      expect(hero, isA<HeroCycleDone>());
      expect(hero.name, 'cycle_done');
    });
  });

  group('done', () {
    test('everything planned is done: done, with what is next', () {
      final hero = _hero(
        _planned(
          [
            _item('s', _wed, PlannedKind.strength),
            _item('n', _wed.addDays(2), PlannedKind.strength),
          ],
          sessions: const [_upper],
        ),
      ) as HeroDone;
      expect(hero.done.single.workoutId, 'u');
      expect(hero.next!.session.planned!.id, 'n');
    });

    test('trained on a day with nothing planned: done', () {
      expect(
        _hero(todayOutlook(today: _wed, sessions: const [_ride])),
        isA<HeroDone>(),
      );
    });

    test('a day covered by an activity imported from Health', () {
      const imported = TodaySession(
        workoutId: 'h',
        title: 'Cycling',
        kind: PlannedKind.cardio,
        minutes: 60,
        importedFrom: importedFromAppleHealth,
      );
      final hero = _hero(
        _planned(
          [_item('c', _wed, PlannedKind.cardio)],
          sessions: const [imported],
        ),
      ) as HeroDone;
      expect(hero.done.single.isImported, isTrue);
    });

    test('trained on a rest day: done wins over rest', () {
      final hero = _hero(
        _planned([_item('r', _wed, PlannedKind.rest)], sessions: [_ride]),
      );
      expect(hero, isA<HeroDone>());
    });
  });

  group('rest', () {
    test('a rest item of the plan', () {
      final hero = _hero(
        _planned([
          _item('r', _wed, PlannedKind.rest),
          _item('t', _wed.addDays(1), PlannedKind.strength),
        ]),
      );
      expect(hero, isA<HeroRest>());
      expect((hero as HeroRest).next!.daysAway, 1);
    });

    test("a weekday the program's schedule leaves free is a rest day "
        'with the next day up next', () {
      final view = programView(
        _program(scheduled: true),
        _wed,
        trainedToday: false,
        trainedYesterday: true,
      );
      final hero =
          _hero(_ofView(view), program: ProgramStanding.following) as HeroRest;
      expect(hero.next!.session.spot!.dayName, 'Lower');
      expect(hero.next!.daysAway, 1);
    });

    test('a weekday the routine week leaves free is a rest day', () {
      final view = routineWeekView(
        today: _wed,
        thisWeek: const ['a', null, null, null, 'a', null, null],
        standing: const {1: 'a', 5: 'a'},
        names: const {'a': 'Push'},
        trainedYesterday: true,
      );
      final hero = _hero(_ofView(view)) as HeroRest;
      expect(hero.next!.session.title, 'Push');
    });
  });

  group('nothing planned', () {
    test('a routine user with no schedule', () {
      final hero = _hero(todayOutlook(today: _wed));
      expect(hero, isA<HeroNothingPlanned>());
      expect((hero as HeroNothingPlanned).next, isNull);
      expect(hero.name, 'nothing_planned');
    });
  });
}
