import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/after_lifting.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/generator/workout_focus.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_distribution.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/strength_load.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';

/// Monday 7 December 2026.
final monday = CalendarDay(2026, 12, 7);

StrengthCandidate _fixed(int weekday, {required bool legs}) =>
    StrengthCandidate(
      plan: StrengthPlan(
        source: StrengthSource.routine,
        routineId: legs ? 'legs' : 'upper',
        legHeavy: legs,
      ),
      load: loadOfFocus(legs ? WorkoutFocus.legs : WorkoutFocus.upper),
      minutes: 60,
      reason: PlanReason.routinePlan,
      title: legs ? 'Legs' : 'Upper',
      weekday: weekday,
    );

/// Upper Monday, legs Tuesday, upper Thursday, legs Friday.
final _fourDays = [
  _fixed(1, legs: false),
  _fixed(2, legs: true),
  _fixed(4, legs: false),
  _fixed(5, legs: true),
];

CardioNeed _block(int minutes) => CardioNeed(
  type: CardioSessionType.easy,
  minutes: minutes,
  modality: CardioModality.bike,
  zone: 2,
  reason: PlanReason.afterLifting,
  afterLifting: true,
);

CardioNeed _easy(int minutes) => CardioNeed(
  type: CardioSessionType.easy,
  minutes: minutes,
  modality: CardioModality.outdoorRun,
  zone: 2,
  reason: PlanReason.zone2Base,
);

const _hard = CardioNeed(
  type: CardioSessionType.intervals,
  minutes: 30,
  modality: CardioModality.treadmill,
  zone: 4,
  reason: PlanReason.hardSession,
);

List<PlannedSession> _plan(
  CardioBudget budget, {
  List<StrengthCandidate>? strength,
  List<PlannedSession> fixed = const [],
}) => planWeek(
  WeekPlannerInput(
    today: monday,
    profile: const TrainingProfile(daysPerWeek: 4),
    strength: strength ?? _fourDays,
    cardioBudget: budget,
    fixed: fixed,
  ),
);

List<PlannedSession> _cardio(List<PlannedSession> week) =>
    week.where((s) => s.kind == PlannedKind.cardio && !s.fixed).toList();

List<PlannedSession> _blocks(List<PlannedSession> week) =>
    _cardio(week).where((s) => s.isAfterLifting).toList();

List<PlannedSession> _standalone(List<PlannedSession> week) =>
    _cardio(week).where((s) => !s.isAfterLifting).toList();

int _minutes(Iterable<PlannedSession> items) =>
    items.fold(0, (sum, s) => sum + (s.minutes ?? 0));

Set<int> _liftingDays(List<PlannedSession> week) => {
  for (final s in week)
    if (s.kind == PlannedKind.strength) s.day.weekday,
};

void main() {
  group('distributeCardio', () {
    test(
      '4 lifting days and 90 minutes: blocks first, the rest standalone',
      () {
        final week = _plan(
          CardioBudget(
            minutesLeft: 90,
            afterLifting: _block(15),
            easy: _easy(30),
          ),
        );
        final blocks = _blocks(week);
        expect(blocks, hasLength(4));
        expect(blocks.map((s) => s.day.weekday).toSet(), _liftingDays(week));
        expect(blocks.every((s) => s.minutes == 15), isTrue);
        final sessions = _standalone(week);
        expect(_minutes(sessions), 30);
        expect(
          sessions.map((s) => s.day.weekday),
          everyElement(isIn({3, 6, 7})),
        );
        expect(_minutes(_cardio(week)), 90);
      },
    );

    test('only standalone: sessions of their length on free days, a small '
        'remainder folded in', () {
      final week = _plan(CardioBudget(minutesLeft: 70, easy: _easy(30)));
      expect(_blocks(week), isEmpty);
      final sessions = _standalone(week);
      // 70 = 2 × 30 + 10: 10 is under the minimum, so 35 + 35.
      expect(sessions.map((s) => s.minutes), [35, 35]);
      for (final s in sessions) {
        expect(_liftingDays(week), isNot(contains(s.day.weekday)));
      }
    });

    test('the last standalone session may be shorter, not under 20', () {
      // Two lifting days leave room for three sessions and a rest day.
      final week = _plan(
        CardioBudget(minutesLeft: 80, easy: _easy(30)),
        strength: [_fixed(1, legs: false), _fixed(4, legs: true)],
      );
      expect(_standalone(week).map((s) => s.minutes).toList()..sort(), [
        20,
        30,
        30,
      ]);
    });

    test('only after lifting: blocks take everything, up to their cap', () {
      final week = _plan(
        CardioBudget(minutesLeft: 40, afterLifting: _block(10)),
      );
      expect(_standalone(week), isEmpty);
      expect(_blocks(week), hasLength(4));
      expect(_minutes(_blocks(week)), 40);
    });

    test('a block after a leg day is at most $legDayBlockMinutes minutes', () {
      final week = _plan(
        CardioBudget(minutesLeft: 100, afterLifting: _block(25)),
      );
      for (final block in _blocks(week)) {
        final legs = block.day.weekday == 2 || block.day.weekday == 5;
        expect(
          block.minutes,
          lessThanOrEqualTo(legs ? legDayBlockMinutes : 30),
        );
      }
    });

    test('a block under $minAfterLiftingMinutes minutes is not planned', () {
      final week = _plan(
        CardioBudget(minutesLeft: 20, afterLifting: _block(15)),
      );
      // 15 on Monday leaves 5: too little for a second block.
      expect(_blocks(week).map((s) => s.minutes), [20]);
    });

    test('own planned cardio counts first', () {
      final run = PlannedSession(
        id: 'own',
        day: monday.addDays(2),
        kind: PlannedKind.cardio,
        minutes: 40,
        fixed: true,
        cardio: const CardioItem(
          type: CardioSessionType.easy,
          modality: CardioModality.outdoorRun,
        ),
      );
      final week = _plan(
        CardioBudget(minutesLeft: 60, easy: _easy(20)),
        fixed: [run],
      );
      expect(_minutes(_cardio(week)), 20);
    });

    test('target met: nothing planned', () {
      final week = _plan(
        CardioBudget(minutesLeft: 0, afterLifting: _block(15), easy: _easy(30)),
      );
      expect(_cardio(week), isEmpty);
    });

    test('hard cardio never on, before or after a leg day', () {
      final week = _plan(
        CardioBudget(
          minutesLeft: 60,
          easy: _easy(30),
          hard: _hard,
          hardCount: 2,
        ),
      );
      const legDays = {2, 5};
      for (final s in _standalone(week)) {
        if (!(s.cardio?.type.isHard ?? false)) continue;
        final d = s.day.weekday;
        expect(legDays, isNot(contains(d)));
        expect(legDays, isNot(contains(d + 1)), reason: 'day before legs');
        expect(legDays, isNot(contains(d - 1)), reason: 'day after legs');
      }
    });

    test('the day after legs takes only easy cardio', () {
      // Legs Monday, Wednesday, Friday and Sunday: every free day follows
      // a leg day.
      final week = _plan(
        CardioBudget(
          minutesLeft: 60,
          easy: _easy(30),
          hard: _hard,
          hardCount: 2,
        ),
        strength: [
          _fixed(1, legs: true),
          _fixed(3, legs: true),
          _fixed(5, legs: true),
          _fixed(7, legs: true),
        ],
      );
      final sessions = _standalone(week);
      expect(sessions, isNotEmpty);
      expect(sessions.any((s) => s.cardio!.type.isHard), isFalse);
      expect(_minutes(sessions), 60);
    });
  });

  group('ownPlannedMinutes', () {
    test('skipped and past items do not count', () {
      PlannedSession item(String id, CalendarDay day) => PlannedSession(
        id: id,
        day: day,
        kind: PlannedKind.cardio,
        minutes: 30,
        fixed: true,
      );
      final input = WeekPlannerInput(
        today: monday.addDays(2),
        profile: const TrainingProfile(),
        strength: const [],
        fixed: [item('past', monday), item('ahead', monday.addDays(3))],
      );
      expect(ownPlannedMinutes(input), 30);
    });
  });
}
