import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/rest/rest_end_signal.dart';
import 'package:soretoday/domain/rest/rest_rules.dart';
import 'package:soretoday/domain/rest/rest_timer.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

final _t0 = DateTime.utc(2026, 12, 9, 10);
final _timer = RestTimer.start(const RestPlan(90, RestKind.set), now: _t0);

void main() {
  group('the notice at the end of a rest', () {
    test('comes at the end, with the tone while the timer sound is on', () {
      for (final beep in [TimerBeep.end, TimerBeep.last5, TimerBeep.last10]) {
        expect(
          restEndNotice(_timer, AppPrefs(timerBeep: beep)),
          RestEndNotice(
            at: _t0.add(const Duration(seconds: 90)),
            withSound: true,
          ),
        );
      }
    });

    test('is silent when the timer sound is off', () {
      final notice = restEndNotice(
        _timer,
        const AppPrefs(timerBeep: TimerBeep.off),
      );
      expect(notice!.withSound, isFalse);
    });

    test('on Android it waits only while the app is out of front', () {
      final prefs = const AppPrefs();
      expect(
        restEndNotice(_timer, prefs, isInFront: true, silentInFront: false),
        isNull,
      );
      expect(
        restEndNotice(_timer, prefs, isInFront: false, silentInFront: false),
        isNotNull,
      );
      // iOS keeps it quiet in front itself: it is always scheduled.
      expect(restEndNotice(_timer, prefs, isInFront: true), isNotNull);
    });

    test('follows a rest made longer or shorter', () {
      final longer = _timer.shifted(15, now: _t0);
      expect(
        restEndNotice(longer, const AppPrefs())!.at,
        _t0.add(const Duration(seconds: 105)),
      );
    });
  });

  group('the app\'s own beep', () {
    test('in front it counts down and ends as set', () {
      RestBeep? beep(int left) => inAppBeep(
        TimerBeep.last5,
        left,
        isInFront: true,
        systemSoundsEnd: true,
      );
      expect(beep(6), isNull);
      expect(beep(5), RestBeep.tick);
      expect(beep(0), RestBeep.end);
    });

    test('out of front on iOS it leaves the end to the notification', () {
      for (final left in [5, 1, 0]) {
        expect(
          inAppBeep(
            TimerBeep.last10,
            left,
            isInFront: false,
            systemSoundsEnd: true,
          ),
          isNull,
        );
      }
    });

    test('out of front on Android it goes on as far as the app runs', () {
      expect(
        inAppBeep(TimerBeep.end, 0, isInFront: false, systemSoundsEnd: false),
        RestBeep.end,
      );
    });

    test('out of front on Android the end plays once', () {
      RestBeep? end({required bool shown, bool inFront = false}) => inAppBeep(
        TimerBeep.last5,
        0,
        isInFront: inFront,
        systemSoundsEnd: false,
        noticeShown: shown,
      );
      expect(end(shown: false), RestBeep.end);
      expect(end(shown: true), isNull);
      expect(end(shown: true, inFront: true), RestBeep.end);
      // The countdown before it is not the notice's.
      expect(
        inAppBeep(
          TimerBeep.last5,
          5,
          isInFront: false,
          systemSoundsEnd: false,
          noticeShown: true,
        ),
        RestBeep.tick,
      );
    });

    test('Android with exact alarms leaves the end to the notice', () {
      expect(
        inAppBeep(TimerBeep.end, 0, isInFront: false, systemSoundsEnd: true),
        isNull,
      );
    });

    test('with the sound off it is silent anywhere', () {
      expect(
        inAppBeep(TimerBeep.off, 0, isInFront: true, systemSoundsEnd: true),
        isNull,
      );
    });
  });

  group('a rest that keeps the app awake', () {
    test('only with the timer on and its sound on', () {
      expect(keepsAppAwake(const AppPrefs()), isTrue);
      for (final beep in [TimerBeep.end, TimerBeep.last5, TimerBeep.last10]) {
        expect(keepsAppAwake(AppPrefs(timerBeep: beep)), isTrue);
      }
      expect(keepsAppAwake(const AppPrefs(timerBeep: TimerBeep.off)), isFalse);
      expect(keepsAppAwake(const AppPrefs(timerEnabled: false)), isFalse);
    });

    test('counts down out of front on iOS too', () {
      RestBeep? beep(int left) => inAppBeep(
        TimerBeep.last5,
        left,
        isInFront: false,
        systemSoundsEnd: true,
        appAwake: true,
      );
      expect(beep(6), isNull);
      expect(beep(5), RestBeep.tick);
      expect(beep(3), RestBeep.lastTick);
      expect(beep(0), RestBeep.end);
    });

    test('leaves the notice silent, as a stand-in', () {
      final notice = restEndNotice(_timer, const AppPrefs(), appAwake: true)!;
      expect(notice.withSound, isFalse);
      expect(notice.at, _timer.endsAt);
    });

    test('on Android still no notice waits in front', () {
      expect(
        restEndNotice(
          _timer,
          const AppPrefs(),
          isInFront: true,
          silentInFront: false,
          appAwake: true,
        ),
        isNull,
      );
    });

    test('sounds the end itself even where the notice showed already', () {
      for (final exact in [true, false]) {
        expect(
          inAppBeep(
            TimerBeep.end,
            0,
            isInFront: false,
            systemSoundsEnd: exact,
            noticeShown: true,
            appAwake: true,
          ),
          RestBeep.end,
        );
      }
    });
  });
}
