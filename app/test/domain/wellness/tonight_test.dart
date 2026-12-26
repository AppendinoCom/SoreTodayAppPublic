import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/tonight.dart';

final _today = CalendarDay(2026, 12, 16);

CheckIn _logged(CalendarDay day, {required ClockTime wake, int hours = 8}) =>
    CheckIn(
      day: day,
      soreness: 2,
      rested: 4,
      stress: 2,
      answeredAt: DateTime.utc(2026, 12, 16, 7),
      bedtime: ClockTime((wake.hour - hours) % 24, wake.minute),
      wakeTime: wake,
      sleepQuality: 4,
    );

SleepInputs _inputs(List<CheckIn> checkIns, {double load = 0}) => SleepInputs(
  days: const {},
  checkIns: {for (final c in checkIns) c.day: c},
  loadPoints: (day) => day == _today ? load : 0,
  goal: 480,
);

void main() {
  test('in bed by the usual wake time less the sleep needed', () {
    final inputs = _inputs([
      for (var i = 0; i < 7; i++)
        _logged(_today.addDays(-i), wake: const ClockTime(7, 0)),
    ]);
    final tonight = tonightOf(inputs, _today);
    expect(tonight.neededMinutes, inputs.neededAfter(_today).minutes);
    expect(tonight.debtMinutes, 0);
    // 7:00 less 8 h → 23:00.
    expect(tonight.bedtimeMinute, 23 * 60);
  });

  test('a harder day and a debt move the bedtime earlier', () {
    final inputs = _inputs([
      for (var i = 0; i < 7; i++)
        _logged(_today.addDays(-i), wake: const ClockTime(7, 0), hours: 6),
    ], load: 80);
    final tonight = tonightOf(inputs, _today);
    expect(tonight.debtMinutes, greaterThan(0));
    expect(tonight.neededMinutes, greaterThan(480));
    expect(tonight.bedtimeMinute, lessThan(23 * 60));
    expect(tonight.bedtimeMinute! % tonightBedtimeStep, 0);
  });

  test('no bedtime with fewer than three nights', () {
    final inputs = _inputs([
      _logged(_today, wake: const ClockTime(7, 0)),
      _logged(_today.addDays(-1), wake: const ClockTime(7, 0)),
    ]);
    expect(tonightOf(inputs, _today).bedtimeMinute, isNull);
    expect(usualWakeTime(inputs, _today), isNull);
  });

  test('the bedtime goes round midnight and to five minutes', () {
    expect(bedtimeFor(6 * 60, 8 * 60), 22 * 60);
    expect(bedtimeFor(60, 8 * 60), 17 * 60);
    expect(bedtimeFor(7 * 60, 8 * 60 + 24), 22 * 60 + 35);
    expect(bedtimeFor(7 * 60 + 2, 8 * 60), 23 * 60);
    // 23:58 rounds to midnight, not 24:00.
    expect(bedtimeFor(7 * 60 + 58, 8 * 60), 0);
  });
}
