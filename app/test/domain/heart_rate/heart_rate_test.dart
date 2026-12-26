import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_choice.dart';
import 'package:soretoday/domain/heart_rate/heart_tally.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_measurement.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

void main() {
  group('measurement', () {
    test('8-bit heart rate', () {
      expect(HeartRateMeasurement.parse([0x00, 72])!.bpm, 72);
    });

    test('16-bit heart rate with contact and RR intervals', () {
      final m = HeartRateMeasurement.parse([
        0x01 | 0x02 | 0x04 | 0x10,
        0x2C, 0x01, // 300
        0x00, 0x04, // 1024 → 1000 ms
        0x00, 0x02, // 512 → 500 ms
      ])!;
      expect(m.bpm, 300);
      expect(m.contact, isTrue);
      expect(m.rrMillis, [1000, 500]);
    });

    test('energy expended is passed over before the intervals', () {
      final m = HeartRateMeasurement.parse([0x08 | 0x10, 140, 9, 9, 0, 4])!;
      expect(m.bpm, 140);
      expect(m.rrMillis, [1000]);
    });

    test('too short is no reading', () {
      expect(HeartRateMeasurement.parse([0x01, 60]), isNull);
      expect(HeartRateMeasurement.parse([0]), isNull);
    });
  });

  group('choice', () {
    final now = DateTime(2026, 12, 8, 19);
    final strap = (bpm: 150, source: 'Polar H10', at: now);
    final watch = (bpm: 140, source: 'Apple Watch', at: now);
    final stale = (
      bpm: 150,
      source: 'Polar H10',
      at: now.subtract(const Duration(seconds: 11)),
    );

    test('automatic takes the strap first, then the watch', () {
      expect(
        chooseHeartRate(
          HeartRateSource.automatic,
          now: now,
          strap: strap,
          watch: watch,
        ),
        strap,
      );
      expect(
        chooseHeartRate(
          HeartRateSource.automatic,
          now: now,
          strap: stale,
          watch: watch,
        ),
        watch,
      );
    });

    test('one source alone never falls back', () {
      expect(
        chooseHeartRate(
          HeartRateSource.strap,
          now: now,
          strap: stale,
          watch: watch,
        ),
        isNull,
      );
      expect(
        chooseHeartRate(
          HeartRateSource.watch,
          now: now,
          strap: strap,
          watch: watch,
        ),
        watch,
      );
      expect(
        chooseHeartRate(
          HeartRateSource.none,
          now: now,
          strap: strap,
          watch: watch,
        ),
        isNull,
      );
    });
  });

  group('tally', () {
    final t0 = DateTime(2026, 12, 8, 19);
    DateTime at(int s) => t0.add(Duration(seconds: s));

    test('time-weighted average, highest and zone seconds', () {
      final tally = HeartTally(zones: HeartZones.parse('120,140,155,170'))
        ..add(130, at(0))
        ..add(150, at(6))
        ..add(160, at(10));
      final r = tally.take()!;
      expect(r.average, ((130 * 6 + 150 * 4) / 10).round());
      expect(r.max, 160);
      expect(r.zoneSeconds, [0, 6, 4, 0, 0]);
    });

    test('a gap with the strap off is not counted; take starts anew', () {
      final tally = HeartTally()
        ..add(130, at(0))
        ..add(130, at(60));
      expect(tally.take(), isNull);
      tally.add(140, at(65));
      expect(tally.take()!.zoneSeconds, isNull);
    });
  });
}
