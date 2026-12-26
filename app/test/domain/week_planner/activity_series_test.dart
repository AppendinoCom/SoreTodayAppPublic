import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/activity_series.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Wednesday 9 December 2026.
final wednesday = CalendarDay(2026, 12, 9);

PlannedSession everyWednesday({CalendarDay? until}) =>
    PlannedSession.ofActivity(
      id: 'ride',
      day: wednesday,
      minutes: 90,
      activity: ActivityPlan(
        type: ActivityType.ride,
        effort: Effort.moderate,
        importance: ActivityImportance.key,
        repeat: ActivityRepeat(until: until),
      ),
    );

void main() {
  group('a weekly series', () {
    test('appears in each coming week without retyping', () {
      final weeks = withSeries(
        const [],
        templates: [everyWednesday()],
        changedIds: const {},
        from: CalendarDay(2026, 12, 7),
        to: CalendarDay(2026, 12, 27),
      );
      expect(weeks.map((s) => s.day.toIso()), [
        '2026-12-09',
        '2026-12-16',
        '2026-12-23',
      ]);
      expect(weeks.every((s) => s.generated && s.seriesId == 'ride'), isTrue);
      expect(weeks.first.id, 'ride@2026-12-09');
      expect(weeks.first.importance, ActivityImportance.key);
      expect(weeks.first.isSeries, isFalse, reason: 'a week is no template');
    });

    test('one skipped week stays skipped, the series goes on', () {
      final template = everyWednesday();
      final skipped = occurrenceOf(template, CalendarDay(2026, 12, 16))
          .copyWith(
            activity: template.activity!.copyWith(
              skipped: true,
              noRepeat: true,
            ),
          );
      final weeks = withSeries(
        [skipped],
        templates: [template],
        changedIds: {skipped.id},
        from: CalendarDay(2026, 12, 7),
        to: CalendarDay(2026, 12, 27),
      );
      expect(weeks, hasLength(3));
      final second = weeks.firstWhere(
        (s) => s.day == CalendarDay(2026, 12, 16),
      );
      expect(second.isSkipped, isTrue);
      expect(second.generated, isFalse);
      expect(weeks.where((s) => !s.isSkipped).map((s) => s.day.toIso()), [
        '2026-12-09',
        '2026-12-23',
      ]);
    });

    test('a week moved to another day is not there twice', () {
      final template = everyWednesday();
      final moved = occurrenceOf(
        template,
        CalendarDay(2026, 12, 16),
      ).copyWith(day: CalendarDay(2026, 12, 17));
      final weeks = withSeries(
        [moved],
        templates: [template],
        changedIds: {moved.id},
        from: CalendarDay(2026, 12, 14),
        to: CalendarDay(2026, 12, 20),
      );
      expect(weeks.map((s) => s.day.toIso()), ['2026-12-17']);
    });

    test('ends where the lifter stopped it', () {
      final ended = endedBefore(everyWednesday(), CalendarDay(2026, 12, 23))!;
      expect(ended.activity!.repeat!.until, CalendarDay(2026, 12, 22));
      final weeks = withSeries(
        const [],
        templates: [ended],
        changedIds: const {},
        from: CalendarDay(2026, 12, 7),
        to: CalendarDay(2027, 1, 10),
      );
      expect(weeks.map((s) => s.day.toIso()), ['2026-12-09', '2026-12-16']);
      expect(endedBefore(everyWednesday(), wednesday), isNull);
    });

    test('importance, repeat and answers survive the stored document', () {
      final template = everyWednesday(until: CalendarDay(2027, 3, 31));
      final answered = template.copyWith(
        activity: template.activity!.answered(
          'day:2026-12-08',
          ProposalAnswer.declined,
        ),
      );
      final back = PlannedSession.fromRow(
        id: answered.id,
        day: answered.day,
        kind: answered.kind,
        order: 0,
        document: answered.toDocument(),
      );
      expect(back.importance, ActivityImportance.key);
      expect(back.activity!.repeat!.until, CalendarDay(2027, 3, 31));
      expect(back.activity!.answers, {
        'day:2026-12-08': ProposalAnswer.declined,
      });
      expect(occurrenceDay('ride@2026-12-16'), CalendarDay(2026, 12, 16));
      expect(occurrenceDay('ride'), isNull);
    });
  });
}
