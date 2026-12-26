import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/biomarker_trend.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/sleep_timing.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/domain/wellness/wellness_history.dart';

final _today = CalendarDay(2026, 12, 16);

WellnessDay _night(CalendarDay day, int bedHour, int bedMinute, int asleep) {
  final from = day.addDays(-1).at(bedHour, bedMinute);
  final to = from.add(Duration(minutes: asleep));
  return WellnessDay(
    day: day,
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

SleepInputs _inputs({
  List<WellnessDay> days = const [],
  List<CheckIn> checkIns = const [],
}) => SleepInputs(
  days: {for (final d in days) d.day: d},
  checkIns: {for (final c in checkIns) c.day: c},
  loadPoints: (_) => 0,
  goal: 480,
);

List<PastDay> _past({
  CalendarDay? first,
  TrendSpan span = TrendSpan.month,
  Set<CalendarDay> checked = const {},
}) => pastDaysOf(
  today: _today,
  span: span,
  firstDay: first,
  readinessOf: (day) => day == _today.addDays(-1) ? 80 : null,
  sleepOf: (day) => day == _today.addDays(-1) ? 75 : null,
  checkedIn: checked.contains,
);

void main() {
  group('sleepTimingOf', () {
    test('no nights: nothing to average, no spread', () {
      final timing = sleepTimingOf(_inputs(), _today, TrendSpan.week);
      expect(timing.nights, isEmpty);
      expect(timing.averageAsleep, isNull);
      expect(timing.bedtimeSpread, isNull);
      expect(timing.bank.balance, 0);
    });

    test('nights across midnight: their spread on the clock face', () {
      final timing = sleepTimingOf(
        _inputs(
          days: [
            _night(_today, 23, 40, 420),
            _night(_today.addDays(-1), 0, 20, 400),
            _night(_today.addDays(-2), 0, 0, 440),
          ],
        ),
        _today,
        TrendSpan.week,
      );
      expect(
        [for (final n in timing.nights) n.day],
        [_today.addDays(-2), _today.addDays(-1), _today],
      );
      expect(timing.nights.last.bedtime, 23 * 60 + 40);
      expect(timing.averageAsleep, 420);
      // Short nights add a share of the debt to the goal.
      expect(timing.averageNeeded, greaterThan(480));
      // Usual midnight: 0, 20 and 20 minutes off.
      expect(timing.bedtimeSpread, 13);
      expect(timing.wakeSpread, isNotNull);
    });

    test('two nights: no spread yet', () {
      final timing = sleepTimingOf(
        _inputs(
          days: [
            _night(_today, 23, 0, 420),
            _night(_today.addDays(-1), 23, 0, 420),
          ],
        ),
        _today,
        TrendSpan.week,
      );
      expect(timing.nights, hasLength(2));
      expect(timing.bedtimeSpread, isNull);
    });

    test('a night logged in the check-in counts, outside the range not', () {
      final timing = sleepTimingOf(
        _inputs(
          days: [_night(_today.addDays(-10), 23, 0, 480)],
          checkIns: [
            CheckIn(
              day: _today,
              soreness: 2,
              rested: 3,
              stress: 2,
              answeredAt: _today.at(8, 0),
              bedtime: const ClockTime(22, 30),
              wakeTime: const ClockTime(6, 30),
              sleepQuality: 3,
            ),
          ],
        ),
        _today,
        TrendSpan.week,
      );
      expect(timing.nights, hasLength(1));
      expect(timing.nights.single.wake, 6 * 60 + 30);
    });
  });

  group('pastDaysOf', () {
    test('no data at all: no days', () {
      expect(_past(), isEmpty);
    });

    test('from the first day with data to yesterday, newest first', () {
      final days = _past(
        first: _today.addDays(-3),
        checked: {_today.addDays(-2)},
      );
      expect(
        [for (final d in days) d.day],
        [_today.addDays(-1), _today.addDays(-2), _today.addDays(-3)],
      );
      expect(days.first.readiness, 80);
      expect(days.first.band, ReadinessBand.high);
      expect(days.first.sleep, 75);
      expect(days[1].checkedIn, isTrue);
      expect(days[2].checkedIn, isFalse);
      expect(days[2].band, isNull);
    });

    test('only the days of the range', () {
      final days = _past(first: _today.addDays(-100), span: TrendSpan.week);
      expect(days, hasLength(7));
      expect(days.last.day, _today.addDays(-7));
    });

    test('data only today: no past day yet', () {
      expect(_past(first: _today), isEmpty);
    });
  });

  group('trendRowsOf', () {
    const prefs = WellnessPrefs(enabled: true);
    const all = TrendData(
      readiness: true,
      sleepScore: true,
      strain: true,
      nights: true,
      checkIns: true,
      biomarkers: true,
      sessions: true,
      pastDays: true,
    );

    test('everything with data, in the order of the page', () {
      expect(trendRowsOf(prefs, all), TrendRow.values);
    });

    test('no health source, no check-in, no log: Body alone', () {
      expect(trendRowsOf(prefs, const TrendData()), [TrendRow.body]);
    });

    test('no health source, no check-in, a training log: Body and load', () {
      expect(
        trendRowsOf(prefs, const TrendData(strain: true, sessions: true)),
        [TrendRow.strain, TrendRow.body, TrendRow.trainingLoad],
      );
    });

    test('check-in only, first week', () {
      expect(
        trendRowsOf(
          prefs,
          const TrendData(
            readiness: true,
            sleepScore: true,
            nights: true,
            checkIns: true,
          ),
        ),
        [
          TrendRow.readiness,
          TrendRow.sleepScore,
          TrendRow.sleepTiming,
          TrendRow.checkIn,
          TrendRow.body,
          TrendRow.biologicalAge,
        ],
      );
    });

    test('each switch hides its row', () {
      const off = WellnessPrefs(
        enabled: true,
        scores: false,
        trainingLoadShown: false,
        muscleRecoveryShown: false,
        sleepShown: false,
        checkInShown: false,
        biomarkersShown: false,
        biologicalAgeShown: false,
      );
      expect(trendRowsOf(off, all), [TrendRow.body, TrendRow.days]);
    });
  });
}
