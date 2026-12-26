import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/biomarker_trend.dart';
import 'package:soretoday/domain/wellness/biomarkers.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_trends.dart';

final _today = CalendarDay(2026, 12, 16);

Map<CalendarDay, double> _daily(int count, double Function(int back) value) => {
  for (var back = 0; back < count; back++) _today.addDays(-back): value(back),
};

CheckIn _checkIn(CalendarDay day, int soreness, int rested, int stress) =>
    CheckIn(
      day: day,
      soreness: soreness,
      rested: rested,
      stress: stress,
      answeredAt: day.at(8, 0),
    );

void main() {
  group('dayTrendOf', () {
    test('no values: no marks, no stats, never seen', () {
      final trend = dayTrendOf(const {}, _today, TrendSpan.month);
      expect(trend.points, isEmpty);
      expect(trend.stats, isNull);
      expect(trend.everSeen, isFalse);
      expect(trend.hasLine, isFalse);
      expect(trend.days, 0);
    });

    test('a mark a day on 7 and 30 days, oldest first, the range only', () {
      final trend = dayTrendOf(
        _daily(40, (back) => 50.0 + back),
        _today,
        TrendSpan.week,
      );
      expect(trend.from, _today.addDays(-6));
      expect(
        [for (final p in trend.points) p.value],
        [56, 55, 54, 53, 52, 51, 50],
      );
      expect(trend.stats!.latest, 50);
      expect(trend.stats!.average, 53);
      expect(trend.stats!.days, 7);
    });

    test('the first week: one value is seen but draws no line', () {
      final trend = dayTrendOf({_today: 70}, _today, TrendSpan.month);
      expect(trend.everSeen, isTrue);
      expect(trend.hasLine, isFalse);
      expect(trend.stats!.latest, 70);
    });

    test('gaps: only days with a value are marked', () {
      final values = {
        _today: 70.0,
        _today.addDays(-3): 60.0,
        _today.addDays(-6): 50.0,
      };
      final trend = dayTrendOf(values, _today, TrendSpan.week);
      expect(trend.days, 3);
      expect(trend.stats!.average, 60);
      expect(trend.hasLine, isTrue);
    });

    test('a value only before the range: seen, nothing in the range', () {
      final trend = dayTrendOf(
        {_today.addDays(-20): 70},
        _today,
        TrendSpan.week,
      );
      expect(trend.everSeen, isTrue);
      expect(trend.points, isEmpty);
      expect(trend.stats, isNull);
    });

    test('later days are left out', () {
      final trend = dayTrendOf(
        {_today.addDays(1): 99, _today: 60},
        _today,
        TrendSpan.week,
      );
      expect([for (final p in trend.points) p.value], [60]);
    });

    test('90 days and 6 months: the mean of each week, back from the '
        'latest', () {
      final trend = dayTrendOf(
        _daily(14, (back) => back < 7 ? 70.0 : 50.0),
        _today,
        TrendSpan.quarter,
      );
      expect(trend.points, hasLength(2));
      expect(trend.points.last.day, _today);
      expect(trend.points.last.value, 70);
      expect(trend.points.last.count, 7);
      expect(trend.points.first.value, 50);
    });
  });

  group('normal band', () {
    test('needs seven scores in the 28 days before the day', () {
      final six = _daily(7, (_) => 70.0)..remove(_today);
      expect(scoreNormalOn(six, _today), isNull);
      final seven = _daily(8, (_) => 70.0);
      expect(scoreNormalOn(seven, _today), (low: 70.0, high: 70.0));
    });

    test('mean ± 1 sd, held within 1 … 100', () {
      final scores = _daily(9, (back) => back.isEven ? 98.0 : 82.0);
      final range = scoreNormalOn(scores, _today)!;
      // 8 scores before today: 4 × 82 and 4 × 98, mean 90, sd 8.
      expect(range.low, 82);
      expect(range.high, 98);
      final high = _daily(9, (back) => back.isEven ? 100.0 : 90.0);
      expect(scoreNormalOn(high, _today)!.high, 100);
    });

    test('a score under the band is marked worse; the trend has the band '
        'as it stands', () {
      final scores = _daily(10, (back) => back == 0 ? 40.0 : 70.0);
      final trend = dayTrendOf(scores, _today, TrendSpan.week, band: true);
      expect(trend.points.last.mark, MarkerMark.worse);
      expect(trend.points.first.mark, isNull);
      expect(trend.normal, isNotNull);
    });

    test('without the band no mark and no normal', () {
      final trend = dayTrendOf(
        _daily(10, (back) => back == 0 ? 40.0 : 70.0),
        _today,
        TrendSpan.week,
      );
      expect(trend.points.last.mark, isNull);
      expect(trend.normal, isNull);
    });
  });

  group('checkInTrendsOf', () {
    test('three lines from the answers', () {
      final trends = checkInTrendsOf(
        [_checkIn(_today, 2, 4, 1), _checkIn(_today.addDays(-1), 4, 2, 3)],
        _today,
        TrendSpan.week,
      );
      expect(trends.everSeen, isTrue);
      expect(trends.soreness.stats!.average, 3);
      expect(trends.rested.stats!.latest, 4);
      expect(trends.stress.stats!.highest, 3);
    });

    test('no check-in: nothing seen', () {
      final trends = checkInTrendsOf(const [], _today, TrendSpan.month);
      expect(trends.everSeen, isFalse);
      expect(trends.stress.points, isEmpty);
    });
  });
}
