import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:soretoday/data/health/health_access.dart';
import 'package:soretoday/domain/site_links.dart';

const _main = 'android/app/src/main';
const _health = 'android.permission.health.';

/// The Health Connect record behind each type the app asks for, as its
/// permissions name it.
const _recordOf = <HealthDataType, String>{
  HealthDataType.WORKOUT: 'EXERCISE',
  HealthDataType.DISTANCE_DELTA: 'DISTANCE',
  HealthDataType.WORKOUT_ROUTE: 'EXERCISE_ROUTE',
  HealthDataType.WEIGHT: 'WEIGHT',
  HealthDataType.BODY_FAT_PERCENTAGE: 'BODY_FAT',
  HealthDataType.LEAN_BODY_MASS: 'LEAN_BODY_MASS',
  HealthDataType.RESTING_HEART_RATE: 'RESTING_HEART_RATE',
  HealthDataType.HEART_RATE: 'HEART_RATE',
  HealthDataType.SLEEP_ASLEEP: 'SLEEP',
  HealthDataType.SLEEP_LIGHT: 'SLEEP',
  HealthDataType.SLEEP_DEEP: 'SLEEP',
  HealthDataType.SLEEP_REM: 'SLEEP',
  HealthDataType.HEART_RATE_VARIABILITY_RMSSD: 'HEART_RATE_VARIABILITY',
  HealthDataType.RESPIRATORY_RATE: 'RESPIRATORY_RATE',
  HealthDataType.BLOOD_OXYGEN: 'OXYGEN_SATURATION',
  HealthDataType.STEPS: 'STEPS',
  HealthDataType.ACTIVE_ENERGY_BURNED: 'ACTIVE_CALORIES_BURNED',
  HealthDataType.VO2_MAX: 'VO2_MAX',
};

/// Debug and profile builds get INTERNET from their own manifests; a release
/// build only has the main one, so without it a store APK cannot sync or
/// fetch exercise media.
void main() {
  final manifest = File('$_main/AndroidManifest.xml').readAsStringSync();

  test('the release manifest asks for INTERNET', () {
    expect(manifest, contains('android:name="android.permission.INTERNET"'));
  });

  test('it declares every Health Connect permission the app asks for, and '
      'no other', () {
    final asked = {
      for (final MapEntry(key: type, value: access) in healthAccess(
        android: true,
      ).entries) ...[
        if (access != HealthDataAccess.WRITE) 'READ_${_recordOf[type]}',
        if (access != HealthDataAccess.READ) 'WRITE_${_recordOf[type]}',
      ],
      for (final type in wellnessSignalTypes)
        // Apple Health's kind of HRV; Health Connect has the other.
        if (type != HealthDataType.HEART_RATE_VARIABILITY_SDNN)
          'READ_${_recordOf[type]}',
      // Asked for apart, where the system has them (PluginWellnessReads).
      'READ_SKIN_TEMPERATURE',
      'READ_HEALTH_DATA_HISTORY',
    };
    final declared = {
      for (final match in RegExp(
        'uses-permission android:name="$_health([A-Z0-9_]+)"',
      ).allMatches(manifest))
        match[1]!,
    };
    expect(declared, asked);
  });

  test('Health Connect opens the privacy policy, not the app', () {
    String activity(String name) => RegExp(
      '<activity(?:-alias)?\\s+android:name="$name".*?</activity(?:-alias)?>',
      dotAll: true,
    ).firstMatch(manifest)![0]!;
    const rationale = 'androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE';
    expect(activity('.HealthPrivacyActivity'), contains(rationale));
    expect(activity('.MainActivity'), isNot(contains(rationale)));
    final usage = activity('ViewPermissionUsageActivity');
    expect(usage, contains('android.intent.action.VIEW_PERMISSION_USAGE'));
    expect(usage, contains('android:targetActivity=".HealthPrivacyActivity"'));

    final strings = File('$_main/res/values/strings.xml').readAsStringSync();
    expect(strings, contains('>${SiteLinks.privacy}#health-data<'));
  });
}
