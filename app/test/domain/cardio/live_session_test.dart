import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/cardio/live_session.dart';
import 'package:soretoday/domain/cardio/zone_live.dart';
import 'package:soretoday/domain/model/planned_set.dart';

void main() {
  test('a plain cardio exercise runs one open segment', () {
    const plain = [PlannedSet(seconds: 600)];
    expect(runsOpenLive(plain), isTrue);
    expect(liveSegmentsOf(plain), [openLiveSegment]);
    expect(openLiveSegment.seconds, isNull);
    expect(openLiveSegment.kind, SegmentKind.steady);
  });

  test('a planned session keeps its own segments', () {
    const target = CardioTarget(kind: SegmentKind.work, effort: 7);
    const planned = [
      PlannedSet(seconds: 60, cardio: target),
      PlannedSet(seconds: 60, cardio: target),
    ];
    expect(runsOpenLive(planned), isFalse);
    expect(liveSegmentsOf(planned), hasLength(2));
  });

  test('the session is logged on the first open set', () {
    expect(openSessionLine([true, false, false]), 1);
    expect(openSessionLine([true, true]), isNull);
    expect(openSessionLine([]), isNull);
  });

  test('the entry takes the time, the distance and the counted heart', () {
    final zones = HeartZones(const [100, 130, 150, 170]);
    final start = DateTime(2026, 12, 12, 18);
    final tracker = const ZoneTracker()
        .add(120, start, zones: zones)
        .add(140, start.add(const Duration(seconds: 60)), zones: zones)
        .add(140, start.add(const Duration(seconds: 120)), zones: zones);
    final entry = openSessionEntry(
      seconds: 935,
      meters: 2104.6,
      tracker: tracker,
      strap: const CardioMetrics(heartRate: 99),
    );
    expect(entry.seconds, 935);
    expect(entry.meters, 2105);
    expect(entry.cardio!.heartRate, 130);
    expect(entry.cardio!.zoneSeconds!.reduce((a, b) => a + b), 120);
  });

  test('without a count the strap tally stands in; no distance is none', () {
    final entry = openSessionEntry(
      seconds: 0,
      meters: 0,
      tracker: const ZoneTracker(),
      strap: const CardioMetrics(heartRate: 131),
    );
    expect(entry.seconds, 1);
    expect(entry.meters, isNull);
    expect(entry.cardio!.heartRate, 131);
  });
}
