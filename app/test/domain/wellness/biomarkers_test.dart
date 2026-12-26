import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/biomarker_tile.dart';
import 'package:soretoday/domain/wellness/biomarker_trend.dart';
import 'package:soretoday/domain/wellness/biomarkers.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness.dart' show typedKind;
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

final _today = CalendarDay(2026, 12, 15);

NightSleep _night(CalendarDay day, int asleep) {
  final end = day.at(7, 0);
  final start = end.subtract(Duration(minutes: asleep + 20));
  return NightSleep(
    start: start,
    end: end,
    asleepFrom: start,
    asleepTo: end,
    asleepMinutes: asleep,
    inBedMinutes: asleep + 20,
    awakeMinutes: 20,
    awakenings: 1,
    hasStages: false,
  );
}

BiomarkerInputs _inputs(
  List<WellnessDay> days, {
  List<CheckIn> checkIns = const [],
  List<WeighIn> weighIns = const [],
}) => BiomarkerInputs(
  sleep: SleepInputs(
    days: {for (final d in days) d.day: d},
    checkIns: {for (final c in checkIns) c.day: c},
    loadPoints: (_) => 0,
    goal: 480,
  ),
  weighIns: weighIns,
);

/// [count] nights of night heart rate before today, 52 and 54 in turn.
List<WellnessDay> _heartNights(int count, {double today = 53}) => [
  for (var back = count; back >= 1; back--)
    WellnessDay(
      day: _today.addDays(-back),
      nightHr: back.isEven ? 52 : 54,
      restingKind: RestingKind.night,
    ),
  WellnessDay(day: _today, nightHr: today, restingKind: RestingKind.night),
];

CheckIn _checkIn(CalendarDay day, {int? restingHr, double? hrv}) => CheckIn(
  day: day,
  soreness: 2,
  rested: 3,
  stress: 2,
  answeredAt: day.at(8, 0),
  restingHr: restingHr,
  hrv: hrv,
);

void main() {
  group('tiles', () {
    test('the latest value of each marker up to the day, none later', () {
      final tiles = biomarkerTilesOf(
        _inputs(
          [
            WellnessDay(
              day: _today.addDays(-2),
              hrv: 48,
              hrvKind: HrvKind.rmssd,
              steps: 9000,
            ),
            WellnessDay(day: _today.addDays(-1), steps: 7000),
            WellnessDay(day: _today.addDays(1), hrv: 60, steps: 100),
          ],
          weighIns: [
            WeighIn(id: 'w', day: _today.addDays(-5), kilograms: 82.4),
          ],
        ),
        _today,
      );
      expect(
        [for (final t in tiles) t.marker],
        [Biomarker.hrv, Biomarker.bodyWeight, Biomarker.steps],
      );
      expect((tiles[0].value, tiles[0].latest.kind), (48, 'rmssd'));
      expect(tiles[1].value, 82.4);
      expect((tiles[2].value, tiles[2].day), (7000, _today.addDays(-1)));
      // Steps: 9000 and 7000 in the last 7 days.
      expect(tiles[2].average, 8000);
    });

    test('nothing stored: no tiles', () {
      expect(biomarkerTilesOf(_inputs(const []), _today), isEmpty);
    });

    test('body weight stays a plain value: no average, no range', () {
      final tile = biomarkerTileOf(
        Biomarker.bodyWeight,
        _inputs(
          const [],
          weighIns: [
            WeighIn(id: 'a', day: _today.addDays(-1), kilograms: 82),
            WeighIn(id: 'b', day: _today, kilograms: 81),
          ],
        ),
        _today,
      )!;
      expect((tile.value, tile.average, tile.range), (81, null, null));
    });

    test('the 7-day average leaves out older days', () {
      final tile = biomarkerTileOf(
        Biomarker.steps,
        _inputs([
          WellnessDay(day: _today.addDays(-7), steps: 20000),
          WellnessDay(day: _today.addDays(-6), steps: 6000),
          WellnessDay(day: _today, steps: 8000),
        ]),
        _today,
      )!;
      expect(tile.average, 7000);
      expect(tile.range, isNull);
    });

    test('a baseline gives the range, mean ± 1 sd', () {
      final tile = biomarkerTileOf(
        Biomarker.nightHr,
        _inputs(_heartNights(25)),
        _today,
      )!;
      // 13 nights of 54 and 12 of 52: mean 53.04, sd about 1.02, held at
      // the floor 1.5.
      expect(tile.range!.low, closeTo(51.54, 0.001));
      expect(tile.range!.high, closeTo(54.54, 0.001));
      expect(tile.mark, isNull);
    });

    test('without a baseline: no range, and the nights so far', () {
      final tile = biomarkerTileOf(
        Biomarker.nightHr,
        _inputs(_heartNights(5)),
        _today,
      )!;
      expect(tile.range, isNull);
      expect(tile.baseline!.nights, 5);
    });

    test('a higher heart rate is marked worse, a lower one better', () {
      final high = biomarkerTileOf(
        Biomarker.nightHr,
        _inputs(_heartNights(25, today: 60)),
        _today,
      )!;
      final low = biomarkerTileOf(
        Biomarker.nightHr,
        _inputs(_heartNights(25, today: 48)),
        _today,
      )!;
      expect((high.mark, low.mark), (MarkerMark.worse, MarkerMark.better));
    });

    test('a typed heart rate is a marker of its own kind', () {
      final tile = biomarkerTileOf(
        Biomarker.nightHr,
        _inputs(
          _heartNights(25).sublist(0, 25),
          checkIns: [_checkIn(_today, restingHr: 58)],
        ),
        _today,
      )!;
      expect(tile.latest.source, MarkerSource.typed);
      expect(tile.latest.kind, typedKind);
      // The watch's nights are another kind: no typed normal yet.
      expect((tile.range, tile.baseline!.nights), (null, 0));
      expect(tile.average, 58);
    });

    test('a watch value wins over the typed one of the same day', () {
      final tile = biomarkerTileOf(
        Biomarker.hrv,
        _inputs(
          [WellnessDay(day: _today, hrv: 50, hrvKind: HrvKind.sdnn)],
          checkIns: [_checkIn(_today, hrv: 70)],
        ),
        _today,
      )!;
      expect((tile.value, tile.latest.source), (50, MarkerSource.measured));
    });
  });

  group('time asleep', () {
    BiomarkerTile asleep(int minutes) => biomarkerTileOf(
      Biomarker.timeAsleep,
      _inputs([WellnessDay(day: _today, sleep: _night(_today, minutes))]),
      _today,
    )!;

    test('exactly 90 % of sleep needed is not marked', () {
      final tile = asleep(432);
      expect(tile.needed, 480);
      expect(tile.mark, isNull);
    });

    test('under 90 % of sleep needed is marked', () {
      expect(asleep(431).mark, MarkerMark.worse);
    });

    test('long sleep is never marked', () {
      expect(asleep(700).mark, isNull);
    });

    test('a logged night counts when the watch has none', () {
      final tile = biomarkerTileOf(
        Biomarker.timeAsleep,
        _inputs(
          const [],
          checkIns: [
            CheckIn(
              day: _today,
              soreness: 2,
              rested: 3,
              stress: 2,
              answeredAt: _today.at(8, 0),
              bedtime: const ClockTime(23, 0),
              wakeTime: const ClockTime(7, 0),
            ),
          ],
        ),
        _today,
      )!;
      expect(tile.latest.source, MarkerSource.logged);
    });
  });

  group('trend', () {
    List<WellnessDay> daily(int count) => [
      for (var back = count - 1; back >= 0; back--)
        WellnessDay(day: _today.addDays(-back), steps: 1000 * (back % 3 + 1)),
    ];

    test('30 days: one mark a day and the summary', () {
      final trend = markerTrendOf(
        Biomarker.steps,
        _inputs(daily(40)),
        _today,
        TrendSpan.month,
      );
      expect(trend.points.length, 30);
      expect(trend.from, _today.addDays(-29));
      final stats = trend.stats!;
      expect(
        (stats.latest, stats.lowest, stats.highest, stats.days),
        (1000, 1000, 3000, 30),
      );
    });

    test('6 months: one bar a week, counted back from the latest day', () {
      final trend = markerTrendOf(
        Biomarker.steps,
        _inputs(daily(20)),
        _today.addDays(2),
        TrendSpan.halfYear,
      );
      // 20 days of values end two days before the range does: weeks end
      // on the latest value, and the oldest is a partial week of 6 days.
      expect([for (final p in trend.points) p.count], [6, 7, 7]);
      expect(trend.points.last.day, _today);
      expect(trend.points.last.value, closeTo(2000, 150));
    });

    test('each day carries the normal as it stood that day', () {
      final trend = markerTrendOf(
        Biomarker.nightHr,
        _inputs(_heartNights(25, today: 60)),
        _today,
        TrendSpan.week,
      );
      expect(trend.points.length, 7);
      // Six days ago the baseline had 19 nights: learning, sd at least 2.5.
      final early = trend.points.first.range!;
      expect(early.high - early.low, closeTo(5, 0.01));
      expect(trend.points.last.mark, MarkerMark.worse);
    });

    test('no value: no points and no summary', () {
      final trend = markerTrendOf(
        Biomarker.spo2,
        _inputs(daily(5)),
        _today,
        TrendSpan.week,
      );
      expect(trend.points, isEmpty);
      expect(trend.stats, isNull);
    });
  });
}
