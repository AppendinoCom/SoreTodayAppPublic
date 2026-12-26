import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';

void main() {
  test('zones from the reserve match the spec example', () {
    final zones = HeartZones.fromReserve(resting: 55, max: 185);
    expect(zones.lowers, [133, 146, 159, 172]);
    expect(zones.zoneOf(120), 1);
    expect(zones.zoneOf(133), 2);
    expect(zones.zoneOf(150), 3);
    expect(zones.zoneOf(190), 5);
    expect(zones.rangeOf(2), (133, 146));
    expect(zones.rangeOf(1), (null, 133));
    expect(zones.rangeOf(5), (172, null));
  });

  test('manual zones win; a higher measured maximum replaces the estimate', () {
    final manual = HeartZones.parse('120, 140, 160, 175');
    expect(heartZonesOf(manual: manual, resting: 55, age: 40), manual);
    expect(estimatedMaxHeartRate(40), 180);
    expect(
      heartZonesOf(resting: 55, age: 40, maxSeen: 185),
      HeartZones.fromReserve(resting: 55, max: 185),
    );
    expect(
      heartZonesOf(resting: 55, age: 40, maxSeen: 170),
      HeartZones.fromReserve(resting: 55, max: 180),
    );
    expect(heartZonesOf(resting: 55), isNull);
  });

  test('unreadable or falling boundaries are refused', () {
    expect(HeartZones.parse('1,2,3'), isNull);
    expect(HeartZones.parse('150,140,160,170'), isNull);
    expect(HeartZones.parse(null), isNull);
  });

  test('zone seconds add up and give the on-target share', () {
    final sum = addZoneSeconds([10, 20, 0, 0, 0], [0, 60, 10]);
    expect(sum, [10, 80, 10, 0, 0]);
    expect(onTargetShare(sum, 2), 0.8);
    expect(onTargetShare([0, 0, 0, 0, 0], 2), 0);
  });
}
