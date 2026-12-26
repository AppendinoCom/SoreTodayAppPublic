import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/gps/gps_route.dart';
import 'package:soretoday/domain/cardio/gps/route_codec.dart';

TrackPoint _p(double meters, double seconds, {double? altitude}) => TrackPoint(
  latitude: 47.5 + meters / 111195,
  longitude: 19.0,
  meters: meters,
  seconds: seconds,
  time: DateTime.utc(
    2026,
    12,
    8,
    7,
  ).add(Duration(milliseconds: (seconds * 1000).round())),
  altitude: altitude,
);

void main() {
  group('splits', () {
    test('kilometres at an even pace, the rest partial', () {
      final route = GpsRoute([
        [for (var m = 0; m <= 2500; m += 10) _p(m.toDouble(), m * 0.3)],
      ]);
      final splits = routeSplits(route, 1000);
      expect([for (final s in splits) s.seconds], [300, 300, 150]);
      expect(splits.last.meters, closeTo(500, 0.01));
      expect(splits.first.paceOver(1000), 300);
    });

    test('miles, read between points across a gap', () {
      final route = GpsRoute([
        [_p(0, 0), _p(1000, 400)],
        [_p(2000, 800), _p(3300, 1320)],
      ]);
      final splits = routeSplits(route, 1609.344);
      expect(splits, hasLength(2));
      expect(splits.first.seconds, 644);
      expect(splits.first.meters, 1609.344);
    });

    test('a tail under a tenth of a unit is left out', () {
      final route = GpsRoute([
        [_p(0, 0), _p(1050, 300)],
      ]);
      expect(routeSplits(route, 1000), hasLength(1));
      expect(routeSplits(GpsRoute.empty, 1000), isEmpty);
    });
  });

  test('climb of a read-back route', () {
    final route = GpsRoute([
      [
        _p(0, 0, altitude: 100),
        _p(10, 3, altitude: 102),
        _p(20, 6, altitude: 110),
        _p(30, 9, altitude: 104),
        _p(40, 12, altitude: 115),
      ],
    ]);
    expect(routeClimb(route), 21);
  });

  group('codec', () {
    test('round trip keeps sections and values to their precision', () {
      final route = GpsRoute([
        [_p(0, 0, altitude: 120.34), _p(3.2, 1.1), _p(6.5, 2.2, altitude: 119)],
        [_p(250, 80, altitude: -3.5)],
      ]);
      final back = RouteCodec.decode(RouteCodec.encode(route));
      expect(back.sections.map((s) => s.length), [3, 1]);
      final a = route.points.toList();
      final b = back.points.toList();
      for (var i = 0; i < a.length; i++) {
        expect(b[i].latitude, closeTo(a[i].latitude, 1e-6));
        expect(b[i].longitude, closeTo(a[i].longitude, 1e-6));
        expect(b[i].meters, closeTo(a[i].meters, 0.05));
        expect(b[i].seconds, closeTo(a[i].seconds, 0.05));
        expect(
          b[i].time.difference(a[i].time).inMilliseconds.abs(),
          lessThanOrEqualTo(50),
        );
        expect(b[i].altitude == null, a[i].altitude == null);
        if (a[i].altitude != null) {
          expect(b[i].altitude, closeTo(a[i].altitude!, 0.05));
        }
      }
    });

    test('an hour at a point every 3 m stays small', () {
      final route = GpsRoute([
        [
          for (var i = 0; i < 3600; i++)
            _p(i * 3.0, i * 1.0, altitude: 100 + i % 7),
        ],
      ]);
      expect(RouteCodec.encode(route).length, lessThan(45000));
    });

    test('rejects bytes that are not a route', () {
      expect(() => RouteCodec.decode([9, 1]), throwsFormatException);
      expect(() => RouteCodec.decode([1, 0, 1, 5]), throwsFormatException);
    });
  });
}
