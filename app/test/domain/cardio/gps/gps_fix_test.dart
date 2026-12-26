import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/gps/gps_fix.dart';
import 'package:soretoday/domain/cardio/gps/gps_profile.dart';

import 'gps_fixtures.dart';

GpsFix _fix(double north, int second, {double accuracy = 5}) => GpsFix(
  latitude: originLat + north / 111195,
  longitude: originLon,
  time: t0.add(Duration(seconds: second)),
  accuracy: accuracy,
);

void main() {
  test('a degree of latitude is about 111 km', () {
    expect(metersBetween(47, 19, 48, 19), closeTo(111195, 1));
    expect(metersBetween(47, 19, 47, 19), 0);
  });

  group('judgeFix', () {
    final run = GpsProfile.of(CardioModality.outdoorRun);

    test('drops fixes with a wide error circle', () {
      expect(
        judgeFix(_fix(0, 0, accuracy: 40), null, run),
        FixVerdict.inaccurate,
      );
      expect(
        judgeFix(_fix(0, 0, accuracy: 0), null, run),
        FixVerdict.inaccurate,
      );
      expect(judgeFix(_fix(0, 0), null, run), FixVerdict.keep);
    });

    test('drops a jump no runner makes, allowing for both errors', () {
      final last = _fix(0, 0);
      expect(judgeFix(_fix(20, 1), last, run), FixVerdict.keep);
      expect(judgeFix(_fix(60, 1), last, run), FixVerdict.tooFast);
    });

    test('a ride may go faster than a run', () {
      final last = _fix(0, 0);
      expect(
        judgeFix(_fix(30, 1), last, GpsProfile.of(CardioModality.outdoorCycle)),
        FixVerdict.keep,
      );
      expect(
        judgeFix(_fix(30, 1), last, GpsProfile.of(CardioModality.walk)),
        FixVerdict.tooFast,
      );
    });

    test('drops a fix that is not after the last', () {
      expect(judgeFix(_fix(1, 0), _fix(0, 0), run), FixVerdict.outOfOrder);
    });
  });
}
