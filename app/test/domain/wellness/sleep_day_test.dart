import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _today = CalendarDay(2026, 12, 16);

/// A measured night ending on [day], asleep from [bed] (local clock) for
/// [asleep] minutes.
WellnessDay _measured(
  CalendarDay day, {
  int asleep = 480,
  ClockTime bed = const ClockTime(23, 0),
  int? naps,
}) {
  final from = day.addDays(-1).at(bed.hour, bed.minute);
  final to = from.add(Duration(minutes: asleep));
  return WellnessDay(
    day: day,
    naps: naps,
    sleep: NightSleep(
      start: from,
      end: to,
      asleepFrom: from,
      asleepTo: to,
      asleepMinutes: asleep,
      inBedMinutes: asleep,
      awakeMinutes: 0,
      awakenings: 0,
      hasStages: false,
    ),
  );
}

CheckIn _logged(
  CalendarDay day, {
  ClockTime bed = const ClockTime(23, 0),
  ClockTime wake = const ClockTime(6, 0),
  int? quality = 4,
}) => CheckIn(
  day: day,
  soreness: 2,
  rested: 4,
  stress: 2,
  answeredAt: DateTime.utc(2026, 12, 16, 7),
  bedtime: bed,
  wakeTime: wake,
  sleepQuality: quality,
);

SleepInputs _inputs({
  List<WellnessDay> days = const [],
  List<CheckIn> checkIns = const [],
  Map<CalendarDay, double> loads = const {},
  int? birthYear,
}) => SleepInputs(
  days: {for (final d in days) d.day: d},
  checkIns: {for (final c in checkIns) c.day: c},
  loadPoints: (day) => loads[day] ?? 0,
  goal: 480,
  birthYear: birthYear,
);

void main() {
  test('a measured night wins over a logged one', () {
    final inputs = _inputs(
      days: [_measured(_today, asleep: 432)],
      checkIns: [_logged(_today)],
    );
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.night, isA<MeasuredNight>());
    expect(sleep.measured, isNotNull);
    expect(sleep.logged, isNull);
  });

  test('without a watch night the check-in night is scored', () {
    final inputs = _inputs(checkIns: [_logged(_today)]);
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.night, isA<LoggedNight>());
    expect(sleep.night!.asleepMinutes, 420);
    // No earlier nights: C stands at 0.8. 420 of 480 → D 0.808.
    expect(sleep.logged!.bedtimeKnown, isFalse);
    expect(sleep.score, 79);
  });

  test('a logged night without quality counts for the bank only', () {
    final inputs = _inputs(checkIns: [_logged(_today, quality: null)]);
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.night, isNotNull);
    expect(sleep.score, isNull);
    expect(sleep.bank.nights.first, -60);
  });

  test('no night, no score', () {
    final sleep = sleepDayOf(_inputs(), _today);
    expect(sleep.night, isNull);
    expect(sleep.score, isNull);
    expect(sleep.tonight.minutes, 480);
  });

  test('the night is scored against the need of the day before', () {
    final yesterday = _today.addDays(-1);
    final inputs = _inputs(
      days: [_measured(_today, asleep: 480)],
      loads: {yesterday: 128, _today: 40},
    );
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.needed.minutes, 512);
    expect(sleep.tonight.minutes, 490);
  });

  test('the bank takes naps and logged nights, newest first', () {
    final inputs = _inputs(
      days: [_measured(_today, asleep: 400, naps: 20)],
      checkIns: [_logged(_today.addDays(-1))],
    );
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.bank.nights.take(3), [-60, -60, null]);
    expect(sleep.bank.balance, closeTo(-60 - 0.85 * 60, 1e-9));
    // Tonight pays back a quarter of the debt.
    expect(sleep.tonight.minutes, 480 + 28);
  });

  test('the usual bedtime comes from the seven nights before', () {
    final inputs = _inputs(
      days: [
        _measured(_today, bed: const ClockTime(23, 24)),
        for (var i = 1; i <= 3; i++)
          _measured(_today.addDays(-i), bed: const ClockTime(23, 4)),
      ],
      checkIns: [_logged(_today.addDays(-4), bed: const ClockTime(23, 4))],
    );
    final sleep = sleepDayOf(inputs, _today);
    expect(sleep.usualBedtime, 23 * 60 + 4);
    expect(sleep.bedtimeDeviation, 20);
    expect(
      sleep.measured!.partOf(SleepPart.bedtime)!.points,
      closeTo(83.3, 0.05),
    );
  });

  test('the deep target follows the age of the day', () {
    final night = WellnessDay(
      day: _today,
      dayHr: 72,
      nightHr: 56,
      sleep: NightSleep(
        start: DateTime(2026, 12, 15, 23),
        end: DateTime(2026, 12, 16, 7),
        asleepFrom: DateTime(2026, 12, 15, 23),
        asleepTo: DateTime(2026, 12, 16, 7),
        asleepMinutes: 432,
        inBedMinutes: 470,
        awakeMinutes: 38,
        awakenings: 2,
        hasStages: true,
        deepMinutes: 62,
        remMinutes: 95,
        lightMinutes: 275,
      ),
    );
    final sleep = sleepDayOf(
      _inputs(days: [night], birthYear: 2026 - 38),
      _today,
    );
    expect(sleep.measured!.partOf(SleepPart.deep)!.points, closeTo(87.3, 0.05));
  });
}
