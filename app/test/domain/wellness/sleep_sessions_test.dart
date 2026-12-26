import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/health/wellness_samples.dart';
import 'package:soretoday/domain/wellness/night_sleep.dart';
import 'package:soretoday/domain/wellness/sleep_sessions.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

/// 13 December 2026, local time, at [hour]:[minute] (hours past 24 run
/// into the next day).
DateTime _at(int hour, [int minute = 0]) =>
    DateTime(2026, 12, 12).add(Duration(hours: hour, minutes: minute));

SleepStageSample _s(
  double from,
  double to,
  SleepStage stage, {
  String source = 'watch',
}) => SleepStageSample(
  start: _at(0, (from * 60).round()),
  end: _at(0, (to * 60).round()),
  stage: stage,
  source: source,
);

final _day = CalendarDay(2026, 12, 13);

void main() {
  group('sessions', () {
    test('spans under 30 minutes apart are one session', () {
      final sessions = sleepSessions([
        _s(23, 25, SleepStage.asleep),
        // 29 minutes later.
        _s(25 + 29 / 60, 30, SleepStage.asleep),
      ]);
      expect(sessions, hasLength(1));
      expect(sessions.single.asleepTime, const Duration(hours: 6, minutes: 31));
    });

    test('a gap of 30 minutes starts another session', () {
      final sessions = sleepSessions([
        _s(23, 25, SleepStage.asleep),
        _s(25.5, 30, SleepStage.asleep),
      ]);
      expect(sessions, hasLength(2));
    });

    test('sources are never merged or added together', () {
      final sessions = sleepSessions([
        _s(23, 30, SleepStage.asleep, source: 'phone'),
        _s(23, 30, SleepStage.light, source: 'watch'),
      ]);
      expect(sessions, hasLength(2));
      expect(
        sessions.map((s) => s.asleepTime),
        everyElement(const Duration(hours: 7)),
      );
    });

    test('a Health Connect session without stages is the sleep', () {
      final session = sleepSessions([
        _s(23, 31, SleepStage.session, source: 'ring'),
        _s(26, 26.5, SleepStage.awake, source: 'ring'),
      ]).single;
      expect(session.asleepTime, const Duration(hours: 7, minutes: 30));
      expect(session.hasStages, isFalse);
    });

    test('sleep ending at 18:00 or later belongs to the next day', () {
      final evening = sleepSessions([_s(14, 18, SleepStage.asleep)]).single;
      final afternoon = sleepSessions([_s(13, 17.9, SleepStage.asleep)]).single;
      expect(evening.day, CalendarDay(2026, 12, 13));
      expect(afternoon.day, CalendarDay(2026, 12, 12));
    });
  });

  group('the day', () {
    test('main sleep needs 3 hours asleep; shorter sessions are naps', () {
      final sessions = sleepSessions([
        _s(25, 27.99, SleepStage.asleep),
        _s(37, 37.25, SleepStage.asleep),
        _s(39, 39.2, SleepStage.asleep),
      ]);
      final day = sleepOfDay(_day, sessions);
      expect(day.main, isNull);
      // 15 minutes counts, 12 does not.
      expect(day.naps.map((n) => n.asleepTime), [
        const Duration(hours: 2, minutes: 59),
        const Duration(minutes: 15),
      ]);
    });

    test('the longest session of 3 hours or more is the main sleep', () {
      final sessions = sleepSessions([
        _s(23, 27, SleepStage.asleep),
        _s(28, 31, SleepStage.asleep),
        _s(38, 38.5, SleepStage.asleep),
      ]);
      final day = sleepOfDay(_day, sessions);
      expect(day.main!.asleepTime, const Duration(hours: 4));
      expect(day.napTime, const Duration(hours: 3, minutes: 30));
    });

    test('of two sources the one with stages wins', () {
      final sessions = sleepSessions([
        _s(22, 31, SleepStage.asleep, source: 'phone'),
        _s(23, 30, SleepStage.light, source: 'watch'),
      ]);
      expect(sleepOfDay(_day, sessions).main!.source, 'watch');
    });

    test('of two sources with stages the one with more sleep wins', () {
      final sessions = sleepSessions([
        _s(23, 29, SleepStage.deep, source: 'ring'),
        _s(23, 30, SleepStage.light, source: 'watch'),
      ]);
      expect(sleepOfDay(_day, sessions).main!.source, 'watch');
    });
  });

  group('the night', () {
    test('stages, in bed, awake and awakenings of 5 minutes or more', () {
      final session = sleepSessions([
        _s(22.5, 23, SleepStage.inBed),
        _s(23, 25, SleepStage.light),
        // 4 minutes awake: not an awakening.
        _s(25, 25 + 4 / 60, SleepStage.awake),
        _s(25 + 4 / 60, 27, SleepStage.deep),
        // 5 minutes awake: one.
        _s(27, 27 + 5 / 60, SleepStage.awake),
        _s(27 + 5 / 60, 29, SleepStage.rem),
        _s(29, 29.5, SleepStage.awake),
      ]).single;
      final night = nightSleepOf(session);
      expect(night.start, _at(22, 30));
      expect(night.end, _at(29, 30));
      expect(night.asleepFrom, _at(23));
      expect(night.asleepTo, _at(29));
      expect(night.inBedMinutes, 7 * 60);
      expect(night.asleepMinutes, 6 * 60 - 9);
      expect(night.awakeMinutes, 60 + 9);
      expect(night.awakenings, 1);
      expect(night.hasStages, isTrue);
      expect(night.lightMinutes, 120);
      expect(night.deepMinutes, 116);
      expect(night.remMinutes, 115);
      expect(night.stages, const [
        SleepSegment(SleepStageKind.light, 30, 120),
        SleepSegment(SleepStageKind.deep, 154, 116),
        SleepSegment(SleepStageKind.rem, 275, 115),
      ]);
    });

    test('the stages travel with the stored night', () {
      final night = nightSleepOf(
        sleepSessions([
          _s(23, 24, SleepStage.light),
          _s(24, 25, SleepStage.deep),
        ]).single,
      );
      final back = NightSleep.fromJson(night.toJson())!;
      expect(back.stages, night.stages);
      expect(back.stages, hasLength(2));
    });

    test('a source that writes only "asleep" has no stages', () {
      final night = nightSleepOf(
        sleepSessions([_s(23, 30, SleepStage.asleep)]).single,
      );
      expect(night.hasStages, isFalse);
      expect(night.deepMinutes, isNull);
      expect(night.remMinutes, isNull);
      expect(night.lightMinutes, isNull);
      expect(night.stages, isEmpty);
      expect(night.toJson().containsKey('stages'), isFalse);
    });
  });
}
