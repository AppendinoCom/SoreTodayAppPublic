import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/reminder_providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../support/test_database.dart';

/// Workout reminders are not scheduled in Wellness focus; their settings
/// are kept and they come back with Workouts focus (docs/APP_FOCUS.md
/// part 6).
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = testDatabase();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 14, 9)),
      ],
    );
    await SettingsRepository(db).put(AppPrefs.keyWorkoutReminder, true);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<List<DateTime>?> times() async {
    // The stream reads the loaded preferences.
    await container.read(prefsProvider.future);
    final sub = container.listen(reminderTimesProvider, (_, _) {});
    addTearDown(sub.close);
    return container.read(reminderTimesProvider.future);
  }

  test('Workouts focus schedules them', () async {
    expect(await times(), isNotNull);
  });

  test('Wellness focus schedules none and keeps the setting', () async {
    await SettingsRepository(db).put(AppFocus.key, AppFocus.wellness.name);
    expect(await times(), isNull);
    final prefs = await container.read(prefsProvider.future);
    expect(prefs.workoutReminder, isTrue);
  });
}
