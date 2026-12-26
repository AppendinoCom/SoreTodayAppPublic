import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/coaching/client_calendar.dart';
import 'package:soretoday/domain/coaching/coach_overview.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/coach_fixtures.dart';

void main() {
  test('reads clients, their program and the feed', () {
    final overview = CoachOverview.fromWire(overviewJson());
    final sam = overview.client(samId)!;
    expect(sam.client.name, 'Sam Client');
    expect(sam.program!.endsSoon, isTrue);
    expect(sam.program!.weeks, 4);
    expect(sam.lastWorkout!.records, 2);
    expect(overview.client(rileyId)!.program, isNull);
    expect(overview.client(rileyId)!.lastWorkout, isNull);
    expect(overview.feed.map((event) => event.kind), [
      FeedKind.workoutFinished,
      FeedKind.plannedMissed,
    ]);
    expect(overview.feed.last.day, CalendarDay(2026, 12, 2));
  });

  test('a run not begun says when it starts; a skipped day is in the feed', () {
    final program = ClientProgram.fromWire({
      'id': 'p1',
      'name': 'Four a week',
      'week': 1,
      'weeks': 8,
      'paused': false,
      'ends_soon': false,
      'starts_on': '2026-12-28',
    });
    expect(program.startsOn, CalendarDay(2026, 12, 28));
    final event = FeedEvent.fromWire({
      'kind': 'day_skipped',
      'at': '2026-12-21T08:00:00.000000Z',
      'client': client(samId, 'Sam Client'),
      'title': 'Lower B',
      'program_name': 'Four a week',
      'week_number': 6,
    });
    expect(
      (event.kind, event.title, event.programName, event.weekNumber),
      (FeedKind.daySkipped, 'Lower B', 'Four a week', 6),
    );
  });

  test('a client without a name goes by the member id', () {
    final json = {...client(samId, ''), 'display_name': null};
    expect(CoachedClient.fromWire(json).name, 'M-$samId');
  });

  test('puts plan, workouts and notes on the days of the week', () {
    final calendar = ClientCalendar.fromWire(calendarJson());
    final week = calendar.week(CalendarDay(2026, 11, 30));
    expect(week, hasLength(7));
    expect(week.first.day, CalendarDay(2026, 11, 30));
    final wednesday = week[2];
    expect(wednesday.planned.single.title, 'Hinge & Pull');
    expect(wednesday.workouts, isEmpty);
    final friday = week[4];
    expect(friday.workouts.single.title, 'Squat & Press');
    expect(friday.notes.single.isRead, isTrue);
    expect(week[6].notes.single.isRead, isFalse);
    expect(week[5].planned, isEmpty);
  });

  test('recent workouts are the finished ones, newest first', () {
    final calendar = ClientCalendar.fromWire(calendarJson());
    expect(calendar.recent().map((w) => w.id), ['w-1', 'w-old']);
    expect(calendar.recent(limit: 1).map((w) => w.id), ['w-1']);
  });
}
