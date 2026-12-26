import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/cardio/zone_live.dart';

final _t0 = DateTime.utc(2026, 12, 9, 18);
DateTime _at(int seconds) => _t0.add(Duration(seconds: seconds));

void main() {
  final zones = HeartZones(const [120, 140, 160, 180]);

  group('zonesOfMaxHeartRate', () {
    test('from a set maximum', () {
      expect(zonesOfMaxHeartRate(max: 200).lowers, [120, 140, 160, 180]);
    });

    test('from the age when no maximum is set', () {
      // Tanaka for 40: 208 - 28 = 180.
      expect(zonesOfMaxHeartRate(age: 40).lowers, [108, 126, 144, 162]);
    });

    test('an assumed maximum when nothing is known', () {
      expect(zonesOfMaxHeartRate().lowers, [114, 133, 152, 171]);
    });
  });

  group('zonePositionOf', () {
    test('in the middle of zone 2', () {
      final p = zonePositionOf(zones, 130);
      expect(p.zone, 2);
      expect(p.position, closeTo(0.5, 1e-9));
    });

    test('at a zone low end', () {
      expect(zonePositionOf(zones, 160), (zone: 4, position: 0.0));
    });

    test('zone 1 and 5 are as wide as their neighbour, clamped', () {
      expect(zonePositionOf(zones, 110).position, closeTo(0.5, 1e-9));
      expect(zonePositionOf(zones, 190).position, closeTo(0.5, 1e-9));
      expect(zonePositionOf(zones, 60).position, 0);
      expect(zonePositionOf(zones, 230).position, 1);
    });
  });

  group('ZoneTracker', () {
    test('counts time at the earlier reading', () {
      var t = const ZoneTracker();
      t = t.add(130, _at(0), zones: zones);
      t = t.add(150, _at(60), zones: zones);
      t = t.add(150, _at(90), zones: zones);
      expect(t.secondsIn(2), 60);
      expect(t.secondsIn(3), 30);
      // (130 × 60 + 150 × 30) / 90 = 136.7
      expect(t.average, 137);
    });

    test('no time counts while paused or across a long gap', () {
      var t = const ZoneTracker();
      t = t.add(130, _at(0), zones: zones);
      t = t.add(130, _at(30), zones: zones, isPaused: true);
      t = t.add(130, _at(400), zones: zones);
      t = t.add(130, _at(410), zones: zones);
      expect(t.secondsIn(2), 10);
    });

    test('a tick without a reading holds the last one', () {
      var t = const ZoneTracker();
      t = t.add(170, _at(0), zones: zones);
      t = t.add(null, _at(20), zones: zones);
      expect(t.secondsIn(4), 20);
      expect(t.lastBpm, 170);
    });

    test('no average before any time counted', () {
      expect(
        const ZoneTracker().add(120, _at(0), zones: zones).average,
        isNull,
      );
    });
  });
}
