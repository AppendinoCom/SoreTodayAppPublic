import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_rebalance.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Monday 7 December 2026.
final monday = CalendarDay(2026, 12, 7);

PlannedSession _cardio(
  String id,
  int day,
  int minutes, {
  bool block = false,
  bool fixed = false,
  List<CardioSegment> segments = const [],
}) => PlannedSession(
  id: id,
  day: monday.addDays(day),
  kind: PlannedKind.cardio,
  minutes: minutes,
  fixed: fixed,
  cardio: CardioItem(
    type: CardioSessionType.easy,
    modality: CardioModality.bike,
    zone: 2,
    afterLifting: block,
    segments: segments,
  ),
);

Map<String, int?> _minutes(List<PlannedSession> week) => {
  for (final s in week) s.id: s.minutes,
};

void main() {
  // 90 minutes: a block Monday and Thursday, sessions Wednesday and
  // Saturday.
  final week = [
    _cardio('mon', 0, 15, block: true),
    _cardio('wed', 2, 30),
    _cardio('thu', 3, 15, block: true),
    _cardio('sat', 5, 30),
  ];

  List<PlannedSession> rebalance({
    required CalendarDay today,
    int doneMinutes = 0,
    Set<String> done = const {},
  }) => rebalanceCardio(
    week,
    today: today,
    target: 90,
    doneMinutes: doneMinutes,
    sessionMinutes: 30,
    isDone: (s) => done.contains(s.id),
  );

  test('a session built from blocks stays as long as its blocks', () {
    const ride = CardioSegment(
      target: CardioTarget(kind: SegmentKind.steady, effort: 4),
      seconds: 1800,
    );
    final shown = rebalanceCardio(
      [
        _cardio('wed', 2, 30, segments: [ride]),
        _cardio('sat', 5, 30),
      ],
      today: monday.addDays(1),
      target: 90,
      doneMinutes: 0,
      sessionMinutes: 45,
      isDone: (_) => false,
    );
    expect(_minutes(shown)['wed'], 30);
    expect(_minutes(shown)['sat'], greaterThan(30));
  });

  test('a skipped block goes onto the sessions still to come', () {
    // Tuesday: Monday's block was not done.
    final shown = rebalance(today: monday.addDays(1));
    expect(_minutes(shown), {'mon': 15, 'wed': 45, 'thu': 15, 'sat': 30});
  });

  test('a short block gives only what it missed', () {
    final shown = rebalance(today: monday.addDays(1), doneMinutes: 10);
    final added = _minutes(shown)['wed']! + _minutes(shown)['sat']! - 60;
    expect(added, 5);
  });

  test('nothing changes when the week is on track', () {
    final shown = rebalance(today: monday.addDays(1), doneMinutes: 15);
    expect(_minutes(shown), _minutes(week));
  });

  test('sessions stretch only so far; then blocks take the rest', () {
    // Friday: Monday's and Thursday's blocks were missed.
    final shown = rebalance(today: monday.addDays(4));
    // Saturday to at most 45, nothing else is ahead.
    expect(_minutes(shown)['sat'], 45);
  });

  test("the lifter's own cardio is never changed", () {
    final own = [_cardio('own', 5, 30, fixed: true)];
    final shown = rebalanceCardio(
      own,
      today: monday,
      target: 90,
      doneMinutes: 0,
      sessionMinutes: 30,
      isDone: (_) => false,
    );
    expect(shown.single.minutes, 30);
  });
}
