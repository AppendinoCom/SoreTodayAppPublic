import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/heart_rate/lifter_zones.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

void main() {
  test('automatic zones come from the reserve, even with zones of the '
      "lifter's own", () {
    const prefs = AppPrefs(maxHeartRate: 185, heartZones: '100,120,140,160');
    expect(automaticZonesOf(prefs, resting: 55, year: 2026), (
      zones: HeartZones([133, 146, 159, 172]),
      from: ZonesFrom.reserve,
    ));
    expect(zonesOfPrefs(prefs, resting: 55, year: 2026)!.lowers, [
      100,
      120,
      140,
      160,
    ]);
  });

  test('without a resting rate they come from the maximum alone', () {
    expect(automaticZonesOf(const AppPrefs(maxHeartRate: 190), year: 2026), (
      zones: HeartZones([114, 133, 152, 171]),
      from: ZonesFrom.maximum,
    ));
    // 208 - 0.7 x 36 = 183.
    expect(automaticZonesOf(const AppPrefs(birthYear: 1990), year: 2026), (
      zones: HeartZones([110, 128, 146, 165]),
      from: ZonesFrom.maximum,
    ));
  });

  test('with nothing known of the heart there are none', () {
    expect(automaticZonesOf(const AppPrefs(), resting: 55, year: 2026), isNull);
    expect(automaticZonesOf(const AppPrefs(), year: 2026), isNull);
  });
}
