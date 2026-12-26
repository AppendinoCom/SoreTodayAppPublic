import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_finisher.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_muscles.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';
import 'package:soretoday/domain/cardio/cardio_stats.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';

import 'cardio_fixtures.dart';

void main() {
  group('the outings and another activity', () {
    test('keep stable ids', () {
      expect(CardioModality.ofId('swim'), CardioModality.swim);
      expect(CardioModality.ofId('cycle'), CardioModality.outdoorCycle);
      expect(CardioModality.ofId('hike'), CardioModality.hike);
      expect(CardioModality.ofId('other'), CardioModality.other);
    });

    test('a swim logs a pace per 100 m, pool, lengths and stroke', () {
      final metrics = CardioModality.swim.metrics;
      expect(CardioModality.swim.paceStyle, PaceStyle.per100m);
      expect(
        metrics,
        containsAll([
          CardioMetric.distance,
          CardioMetric.pace,
          CardioMetric.poolLength,
          CardioMetric.laps,
          CardioMetric.stroke,
        ]),
      );
      expect(metrics, isNot(contains(CardioMetric.incline)));
      expect(metrics, isNot(contains(CardioMetric.level)));
    });

    test('a ride logs speed and climb; a hike distance and climb', () {
      expect(
        CardioModality.outdoorCycle.metrics,
        containsAll([
          CardioMetric.distance,
          CardioMetric.speed,
          CardioMetric.elevation,
        ]),
      );
      final hike = CardioModality.hike.metrics;
      expect(
        hike,
        containsAll([CardioMetric.distance, CardioMetric.elevation]),
      );
      expect(hike, isNot(contains(CardioMetric.pace)));
      expect(hike, isNot(contains(CardioMetric.incline)));
    });

    test('another activity goes by time and effort only', () {
      expect(CardioModality.other.metrics, [
        CardioMetric.duration,
        CardioMetric.effort,
        CardioMetric.heartRate,
        CardioMetric.calories,
      ]);
      expect(CardioModality.other.hasDistance, isFalse);
    });

    test('a swim spares the legs most, a hike is near the stairs', () {
      final gentlest = CardioModality.values.reduce(
        (a, b) => a.legLoad <= b.legLoad ? a : b,
      );
      expect(gentlest, CardioModality.swim);
      expect(
        CardioModality.hike.legLoad,
        inInclusiveRange(
          CardioModality.outdoorCycle.legLoad,
          CardioModality.stairClimber.legLoad,
        ),
      );
    });

    test('each has an exercise of its own in the library', () {
      for (final m in [
        CardioModality.swim,
        CardioModality.outdoorCycle,
        CardioModality.hike,
        CardioModality.other,
      ]) {
        final id = cardioExerciseId(m).replaceFirst('lib.', '');
        final entry = cardioLibraryEntries.singleWhere((e) => e.id == id);
        expect(entry.inputMode, SetInputMode.distance, reason: m.name);
        expect(
          modalityOfExercise(
            Exercise(id: 'x', name: entry.name, libraryId: entry.id),
          ),
          m,
        );
      }
    });

    test('an own exercise named for a swim or a hike is one', () {
      Exercise named(String name) =>
          Exercise(id: name, name: name, inputMode: SetInputMode.distance);
      expect(modalityOfExercise(named('Lake swim')), CardioModality.swim);
      expect(modalityOfExercise(named('Mountain hike')), CardioModality.hike);
      expect(modalityOfExercise(named('Dog walk')), CardioModality.walk);
    });

    test('outings are always there, another activity never', () {
      final shoes = availableModalities({});
      expect(
        shoes,
        containsAll([
          CardioModality.swim,
          CardioModality.outdoorCycle,
          CardioModality.hike,
        ]),
      );
      expect(availableModalities(null), isNot(contains(CardioModality.other)));
    });
  });

  group('swim paces', () {
    test('a beginner swims easy near 2:45–3:05 per 100 m', () {
      final paces = pacesFor(CardioModality.swim, const [], now: monday)!;
      expect(paces.isOwn, isFalse);
      expect(paces.easy.from / 10, closeTo(165, 1));
      expect(paces.easy.to / 10, closeTo(186, 1));
    });

    test('a 750 m swim counts; runs do not', () {
      final swim = activity(3, modality: CardioModality.swim, minutes: 15);
      final paces = pacesFor(CardioModality.swim, [
        CardioEffort(
          modality: CardioModality.swim,
          meters: 750,
          seconds: 900,
          at: swim.at,
        ),
        ...activity(2, meters: 5000, minutes: 20).efforts,
      ], now: monday)!;
      expect(paces.isOwn, isTrue);
      expect(paces.fiveKPace, greaterThan(1000));
    });

    test('best swim efforts are kept over 400 m to 1500 m', () {
      expect(effortDistances(CardioModality.swim), [400, 1000, 1500]);
    });

    test('a swim of 500 m makes a point of the pace trend', () {
      final trend = paceTrend([
        activity(2, modality: CardioModality.swim, minutes: 12, meters: 500),
      ], CardioModality.swim);
      expect(trend.single.pace, 1440);
    });
  });

  group('swim details', () {
    test('travel as JSON and back', () {
      const metrics = CardioMetrics(
        poolLength: 25,
        laps: 40,
        stroke: SwimStroke.breaststroke,
        effort: 6,
        elevation: 120,
      );
      expect(CardioMetrics.fromJson(metrics.toJson()), metrics);
      expect(metrics.toJson(), {
        'elev': 120,
        'pool': 25,
        'laps': 40,
        'stroke': 'breaststroke',
        'effort': 6,
      });
    });

    test('an unknown stroke is dropped, not an error', () {
      expect(
        CardioMetrics.fromJson({'stroke': 'doggy', 'laps': 4})!.stroke,
        isNull,
      );
    });

    test('lengths of a pool make a distance', () {
      expect(swumMeters(poolLength: 25, laps: 40), 1000);
      expect(swumMeters(poolLength: 25), isNull);
    });

    test('a whole swim spreads the pool on every set, lengths on the last', () {
      final spread = spreadOverSession(
        const CardioMetrics(poolLength: 50, laps: 30, elevation: 10),
        3,
      );
      expect(spread.map((m) => m.poolLength), [50, 50, 50]);
      expect(spread.map((m) => m.laps), [null, null, 30]);
      expect(spread.map((m) => m.elevation), [null, null, 10]);
    });
  });

  test('a finisher after lifting is never an outing', () {
    for (final legs in [1.0, 0.4]) {
      final session = cardioFinisher(
        available: availableModalities(null),
        legFreshness: legs,
      );
      expect(session.modality.isOuting, isFalse, reason: '$legs');
    }
  });
}
