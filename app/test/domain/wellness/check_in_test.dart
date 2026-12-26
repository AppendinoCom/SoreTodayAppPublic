import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_focus.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/check_in_prompt.dart';
import 'package:soretoday/domain/wellness/check_in_rules.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _day = CalendarDay(2026, 12, 16);
final _at = DateTime.utc(2026, 12, 16, 7, 20);

CheckIn _checkIn({
  int soreness = 2,
  int rested = 4,
  int stress = 2,
  ClockTime? bedtime,
  ClockTime? wakeTime,
  int? sleepQuality,
  int? restingHr,
  double? hrv,
}) => CheckIn(
  day: _day,
  soreness: soreness,
  rested: rested,
  stress: stress,
  answeredAt: _at,
  bedtime: bedtime,
  wakeTime: wakeTime,
  sleepQuality: sleepQuality,
  restingHr: restingHr,
  hrv: hrv,
);

CheckIn _night(ClockTime bed, ClockTime wake) =>
    _checkIn(bedtime: bed, wakeTime: wake, sleepQuality: 4);

void main() {
  group('the night', () {
    test('runs across midnight', () {
      expect(nightMinutes(const ClockTime(23, 0), const ClockTime(6, 0)), 420);
      expect(nightMinutes(const ClockTime(1, 30), const ClockTime(8, 0)), 390);
      expect(nightMinutes(const ClockTime(6, 0), const ClockTime(6, 0)), 0);
      expect(
        _night(const ClockTime(23, 20), const ClockTime(23, 50)).nightLength,
        30,
      );
    });

    test('a clock time reads back from its text and nothing else', () {
      expect(ClockTime.tryParse('07:05'), const ClockTime(7, 5));
      expect(const ClockTime(7, 5).toText(), '07:05');
      expect(ClockTime.tryParse('24:00'), isNull);
      expect(ClockTime.tryParse('7:05'), isNull);
      expect(ClockTime.tryParse(705), isNull);
    });
  });

  group('checks before saving', () {
    test('the three answers alone are fine', () {
      expect(checkInProblems(_checkIn()), isEmpty);
      expect(nightNeedsConfirming(_checkIn()), isFalse);
    });

    test('an answer outside 1 … 5 is refused', () {
      expect(checkInProblems(_checkIn(soreness: 0)), [
        CheckInProblem.answerOutOfRange,
      ]);
      expect(checkInProblems(_checkIn(stress: 6)), [
        CheckInProblem.answerOutOfRange,
      ]);
    });

    test('a night needs both times, apart, and a quality', () {
      expect(checkInProblems(_checkIn(bedtime: const ClockTime(23, 0))), [
        CheckInProblem.nightIncomplete,
      ]);
      expect(
        checkInProblems(_night(const ClockTime(6, 0), const ClockTime(6, 0))),
        [CheckInProblem.nightEmpty],
      );
      expect(checkInProblems(_checkIn(sleepQuality: 3)), [
        CheckInProblem.qualityWithoutNight,
      ]);
      expect(
        checkInProblems(_night(const ClockTime(23, 0), const ClockTime(6, 0))),
        isEmpty,
      );
    });

    test('a night under 1 hour or over 14 asks first', () {
      bool asks(ClockTime bed, ClockTime wake) =>
          nightNeedsConfirming(_night(bed, wake));
      expect(asks(const ClockTime(23, 20), const ClockTime(23, 50)), isTrue);
      expect(asks(const ClockTime(23, 0), const ClockTime(0, 0)), isFalse);
      expect(asks(const ClockTime(20, 0), const ClockTime(10, 0)), isFalse);
      expect(asks(const ClockTime(20, 0), const ClockTime(10, 1)), isTrue);
    });

    test('typed heart values stay within their ranges', () {
      expect(checkInProblems(_checkIn(restingHr: 30, hrv: 5)), isEmpty);
      expect(checkInProblems(_checkIn(restingHr: 130, hrv: 250)), isEmpty);
      expect(checkInProblems(_checkIn(restingHr: 29)), [
        CheckInProblem.restingHrOutOfRange,
      ]);
      expect(checkInProblems(_checkIn(hrv: 251)), [
        CheckInProblem.hrvOutOfRange,
      ]);
    });
  });

  group('the stored document', () {
    test('comes back the same', () {
      final full = _checkIn(
        bedtime: const ClockTime(23, 0),
        wakeTime: const ClockTime(6, 0),
        sleepQuality: 4,
        restingHr: 54,
        hrv: 52.04,
      );
      final json = full.toJson();
      expect(json['bedtime'], '23:00');
      expect(json['hrv'], 52.0);
      final back = CheckIn.fromJson(_day, json)!;
      expect(back.toJson(), json);
      expect(back.nightLength, 420);
    });

    test('without one of the three answers is no check-in', () {
      final json = _checkIn().toJson()..remove('stress');
      expect(CheckIn.fromJson(_day, json), isNull);
    });

    test('a value of the wrong kind reads as missing', () {
      final json = _checkIn().toJson()
        ..['bedtime'] = 2300
        ..['hrv'] = 'high';
      final back = CheckIn.fromJson(_day, json)!;
      expect(back.bedtime, isNull);
      expect(back.hrv, isNull);
    });
  });

  group('the cards', () {
    const on = WellnessPrefs(enabled: true, dailyCheckIn: true);
    final yesterday = _day.addDays(-1);

    test('Today asks while unanswered, and only then', () {
      expect(todayCheckInCard(on, _day, null), CheckInCard.ask);
      expect(todayCheckInCard(on, _day, _checkIn()), CheckInCard.none);
    });

    test('nothing asks with the check-in or Wellness off', () {
      const noCheckIn = WellnessPrefs(enabled: true);
      const off = WellnessPrefs(dailyCheckIn: true);
      expect(todayCheckInCard(noCheckIn, _day, null), CheckInCard.none);
      expect(todayCheckInCard(off, _day, null), CheckInCard.none);
      expect(tabCheckInCard(noCheckIn, _day, _day, null), CheckInCard.none);
      expect(tabCheckInCard(off, _day, _day, _checkIn()), CheckInCard.none);
    });

    test('Wellness focus turns Wellness on with its switch off', () {
      const focused = WellnessPrefs(
        dailyCheckIn: true,
        focus: AppFocus.wellness,
      );
      expect(todayCheckInCard(focused, _day, null), CheckInCard.ask);
      expect(tabCheckInCard(focused, _day, _day, null), CheckInCard.ask);
    });

    test('Not today puts it away for that day only', () {
      final skipped = WellnessPrefs(
        enabled: true,
        dailyCheckIn: true,
        checkInSkipped: {_day.toIso()},
      );
      expect(todayCheckInCard(skipped, _day, null), CheckInCard.none);
      expect(tabCheckInCard(skipped, _day, _day, null), CheckInCard.none);
      expect(tabCheckInCard(skipped, yesterday, _day, null), CheckInCard.ask);
    });

    test('the tab shows the answers while its switch is on', () {
      expect(tabCheckInCard(on, _day, _day, _checkIn()), CheckInCard.answers);
      const hidden = WellnessPrefs(
        enabled: true,
        dailyCheckIn: true,
        checkInShown: false,
      );
      expect(tabCheckInCard(hidden, _day, _day, _checkIn()), CheckInCard.none);
      // Answers already given show with the daily check-in off.
      const stopped = WellnessPrefs(enabled: true);
      expect(
        tabCheckInCard(stopped, _day, _day, _checkIn()),
        CheckInCard.answers,
      );
    });

    test('a day to come asks nothing', () {
      expect(tabCheckInCard(on, _day.addDays(1), _day, null), CheckInCard.none);
    });
  });

  test('the night is asked only without a measured one', () {
    final measured = WellnessDay(
      day: _day,
      sleep: NightSleep(
        start: DateTime.utc(2026, 12, 15, 23),
        end: DateTime.utc(2026, 12, 16, 6),
        asleepFrom: DateTime.utc(2026, 12, 15, 23, 10),
        asleepTo: DateTime.utc(2026, 12, 16, 6),
        asleepMinutes: 400,
        inBedMinutes: 420,
        awakeMinutes: 20,
        awakenings: 1,
        hasStages: false,
      ),
      nightHr: 54,
    );
    final withWatch = CheckInQuestions.of(measured);
    expect(withWatch.night, isFalse);
    expect(withWatch.restingHr, isFalse);
    expect(withWatch.hrv, isTrue);
    final without = CheckInQuestions.of(null);
    expect([without.night, without.restingHr, without.hrv], everyElement(true));
  });

  test('Not today is remembered for the last 31 days', () {
    final many = {for (var i = 0; i < 40; i++) _day.addDays(-i - 1).toIso()};
    final kept = skippedWith(many, _day);
    expect(kept.length, WellnessPrefs.skippedDaysKept);
    expect(kept.last, _day.toIso());
    expect(skippedWith(const {}, _day), [_day.toIso()]);
  });

  test('the switches read back, and a broken list reads as none', () {
    final prefs = WellnessPrefs.fromMap({
      WellnessPrefs.keyDailyCheckIn: true,
      WellnessPrefs.keyCheckInShown: false,
      WellnessPrefs.keyCheckInSkipped: ['2026-12-16', 3],
      WellnessPrefs.keyGuideSeen: true,
    });
    expect(prefs.dailyCheckIn, isTrue);
    expect(prefs.checkInShown, isFalse);
    expect(prefs.checkInSkipped, {'2026-12-16'});
    expect(prefs.guideSeen, isTrue);
    expect(WellnessPrefs.fromMap(prefs.toMap()).toMap(), prefs.toMap());
    final broken = WellnessPrefs.fromMap({
      WellnessPrefs.keyCheckInSkipped: 'x',
    });
    expect(broken.checkInSkipped, isEmpty);
    expect(const WellnessPrefs().dailyCheckIn, isFalse);
  });
}
