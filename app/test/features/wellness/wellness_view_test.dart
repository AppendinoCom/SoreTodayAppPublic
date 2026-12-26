import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/wellness/wellness_view.dart';

final _today = CalendarDay(2026, 12, 15);

Map<BaselineSignal, Baseline> _nights(int nights) => {
  BaselineSignal.hrv: Baseline(
    signal: BaselineSignal.hrv,
    state: BaselineState.none,
    nights: nights,
  ),
};

void main() {
  group('the dials', () {
    test('not connected comes first', () {
      final view = scoresViewOf(
        connected: false,
        asked: false,
        day: null,
        baselines: const {},
      );
      expect(view.state, ScoresState.notConnected);
    });

    test('connected before Wellness: needs access', () {
      final view = scoresViewOf(
        connected: true,
        asked: false,
        day: null,
        baselines: const {},
      );
      expect(view.state, ScoresState.needsAccess);
    });

    test('no night stored: no data', () {
      expect(
        scoresViewOf(
          connected: true,
          asked: true,
          day: WellnessDay(day: _today, steps: 4000),
          baselines: _nights(10),
        ).state,
        ScoresState.noNight,
      );
    });

    test('learning counts to 7 nights, then to 21', () {
      final day = WellnessDay(day: _today, hrv: 50, hrvKind: HrvKind.sdnn);
      final early = scoresViewOf(
        connected: true,
        asked: true,
        day: day,
        baselines: _nights(4),
      );
      expect(
        (early.state, early.nights, early.learningOf),
        (ScoresState.learning, 4, 7),
      );
      final later = scoresViewOf(
        connected: true,
        asked: true,
        day: day,
        baselines: _nights(12),
      );
      expect(later.learningOf, 21);
      final ready = scoresViewOf(
        connected: true,
        asked: true,
        day: day,
        baselines: _nights(21),
      );
      expect(ready.state, ScoresState.notScored);
    });
  });
}
