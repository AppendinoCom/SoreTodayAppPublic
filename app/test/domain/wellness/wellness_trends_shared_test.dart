import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/biomarker_trend.dart';
import 'package:soretoday/domain/wellness/sleep_timing.dart';
import 'package:soretoday/domain/wellness/wellness_trends.dart';

/// The marks and sums of the trend charts, which the web works out from the
/// same day numbers (`web/src/wellness/trends.shared.test.ts`): a mark a
/// day or a week, the figures of a range and how far bedtimes stray.
const _fixture = '../fixtures/wellness-trends.json';

const _pretty = JsonEncoder.withIndent('  ');

final _on = CalendarDay.tryParse('2026-12-14')!;

/// 200 days of a made-up score with days left out: single ones, and two
/// whole weeks; the last value is two days old.
Map<CalendarDay, double> _values() => {
  for (var back = 199; back >= 2; back--)
    if (back % 5 != 3 && (back < 40 || back > 55))
      _on.addDays(-back): 50.0 + (back * 7) % 31 + (back % 4) / 4,
};

const _clocks = <String, List<int>>{
  'too few': [1380, 1390],
  'around midnight': [1410, 1435, 10, 25, 1400],
  'mornings': [380, 402, 395, 371],
  'without a mean': [0, 360, 720, 1080],
};

Map<String, Object?> _case(DayTrend trend) => {
  'days': trend.span.days,
  'from': trend.from.toString(),
  'points': [
    for (final point in trend.points)
      {'day': point.day.toString(), 'value': point.value, 'count': point.count},
  ],
  if (trend.stats case final stats?)
    'stats': {
      'latest': stats.latest,
      'average': stats.average,
      'lowest': stats.lowest,
      'highest': stats.highest,
      'days': stats.days,
    },
};

void main() {
  test('the marks, figures and spreads are the ones of the shared cases', () {
    final values = _values();
    final made = {
      'on': _on.toString(),
      'values': {
        for (final MapEntry(:key, :value) in values.entries) '$key': value,
      },
      'spans': [
        for (final span in TrendSpan.values)
          _case(dayTrendOf(values, _on, span)),
      ],
      'none': _case(dayTrendOf(const {}, _on, TrendSpan.quarter)),
      'clocks': [
        for (final MapEntry(key: name, value: minutes) in _clocks.entries)
          {'name': name, 'minutes': minutes, 'spread': clockSpread(minutes)},
      ],
    };
    final file = File(_fixture);
    if (Platform.environment.containsKey('WRITE_SHARED_CASES')) {
      file.writeAsStringSync('${_pretty.convert(made)}\n');
    }
    // Through JSON, as the case is stored: 5.0 and 5 are one number.
    expect(jsonDecode(jsonEncode(made)), jsonDecode(file.readAsStringSync()));
  });
}
