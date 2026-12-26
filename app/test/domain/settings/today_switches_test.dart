import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/profile_sections.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

/// The Tonight and Activity today switches (docs/APP_FOCUS.md decision 8)
/// and the connect card's *Not now* (3.4, T4).
void main() {
  test('both switches on by default; Not now never said', () {
    const prefs = WellnessPrefs();
    expect(prefs.tonightShown, isTrue);
    expect(prefs.activityShown, isTrue);
    expect(prefs.connectNotNow, isNull);
  });

  test('stored under their own keys and read back', () {
    final map = const AppPrefs().withChanges({
      WellnessPrefs.keyTonightShown: false,
      WellnessPrefs.keyActivityShown: false,
      WellnessPrefs.keyConnectNotNow: '2026-12-14',
    }).toMap();
    final read = AppPrefs.fromMap(map).wellness;
    expect(read.tonightShown, isFalse);
    expect(read.activityShown, isFalse);
    expect(read.connectNotNow, CalendarDay(2026, 12, 14));
  });

  test('a Not now that is not a day reads as never', () {
    final read = AppPrefs.fromMap(const {
      WellnessPrefs.keyConnectNotNow: 'soon',
    }).wellness;
    expect(read.connectNotNow, isNull);
  });

  test('the guide turns them on with the other cards', () {
    expect(WellnessPrefs.cardKeys, contains(WellnessPrefs.keyTonightShown));
    expect(WellnessPrefs.cardKeys, contains(WellnessPrefs.keyActivityShown));
  });

  test('the switches show in Profile in Wellness focus only', () {
    expect(AppFocus.wellness.showsTodayExtras, isTrue);
    expect(AppFocus.workouts.showsTodayExtras, isFalse);
  });

  test('Readiness on Today is a switch in Workouts focus only: in Wellness '
      'focus the hero is Today', () {
    expect(AppFocus.workouts.showsReadinessOnToday, isTrue);
    expect(AppFocus.wellness.showsReadinessOnToday, isFalse);
  });
}
