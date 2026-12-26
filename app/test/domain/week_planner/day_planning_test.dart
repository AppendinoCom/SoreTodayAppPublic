import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/day_planning.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Thursday 10 December 2026.
final _today = CalendarDay(2026, 12, 10);

void main() {
  group('planning a day', () {
    test('today and the days after it are planned on that day', () {
      for (final day in [_today, _today.addDays(1), _today.addDays(12)]) {
        final planning = planningFor(day, _today);
        expect(planning, isA<PlanThisDay>());
        expect(planning.target, day);
      }
    });

    test('a day gone plans the next one of its weekday', () {
      // Tuesday 8 Dec is over: the next Tuesday is the 15th.
      final planning = planningFor(CalendarDay(2026, 12, 8), _today);
      expect(planning, isA<PlanNextOfWeekday>());
      expect(planning.target, CalendarDay(2026, 12, 15));
      expect((planning as PlanNextOfWeekday).past, CalendarDay(2026, 12, 8));
    });

    test('the same weekday last week is today', () {
      final lastThursday = _today.addDays(-7);
      expect(planningFor(lastThursday, _today).target, _today);
    });

    test('a weekday weeks back still lands in the coming week', () {
      final longAgo = CalendarDay(2026, 11, 2); // a Monday
      expect(nextOccurrence(longAgo, _today), CalendarDay(2026, 12, 14));
    });
  });

  group('weeks', () {
    test('are named from this one', () {
      expect(WeekPosition.of(_today, _today), WeekPosition.current);
      expect(
        WeekPosition.of(CalendarDay(2026, 12, 7), _today),
        WeekPosition.current,
      );
      expect(
        WeekPosition.of(CalendarDay(2026, 12, 15), _today),
        WeekPosition.next,
      );
      expect(
        WeekPosition.of(CalendarDay(2026, 12, 6), _today),
        WeekPosition.last,
      );
      expect(
        WeekPosition.of(CalendarDay(2026, 12, 21), _today),
        WeekPosition.other,
      );
      expect(
        WeekPosition.of(CalendarDay(2026, 11, 29), _today),
        WeekPosition.other,
      );
    });

    test('are reached by their offset from this one', () {
      expect(weekAt(_today, 0), CalendarDay(2026, 12, 7));
      expect(weekAt(_today, 1), CalendarDay(2026, 12, 14));
      expect(weekAt(_today, -1), CalendarDay(2026, 11, 30));
    });
  });

  group('the days an activity can be planned on', () {
    test('are today and the week after it for a day close by', () {
      final days = plannableDays(_today, _today.addDays(1));
      expect(days.first, _today);
      expect(days.length, 8);
    });

    test('are the days of its own week for a day further out', () {
      final later = CalendarDay(2026, 12, 22); // Tuesday in two weeks
      final days = plannableDays(_today, later);
      expect(days.first, CalendarDay(2026, 12, 21));
      expect(days.last, CalendarDay(2026, 12, 27));
      expect(days, contains(later));
    });
  });

  test('lifting of their own can name the routine it starts as', () {
    final session = PlannedSession.ofActivity(
      id: 'push',
      day: CalendarDay(2026, 12, 15),
      title: 'Push day',
      strength: const StrengthPlan(
        source: StrengthSource.routine,
        routineId: 'r1',
      ),
      activity: const ActivityPlan(type: ActivityType.strength),
    );
    final back = PlannedSession.fromRow(
      id: session.id,
      day: session.day,
      kind: session.kind,
      order: 0,
      document: session.toDocument(),
    );
    expect(back.kind, PlannedKind.strength);
    expect(back.strength?.routineId, 'r1');
    expect(back.title, 'Push day');
    expect(back.fixed, isTrue);

    // Anything else drops it.
    final run = PlannedSession.ofActivity(
      id: 'run',
      day: session.day,
      strength: const StrengthPlan(source: StrengthSource.smart),
      activity: const ActivityPlan(type: ActivityType.run),
    );
    expect(run.strength, isNull);
  });
}
