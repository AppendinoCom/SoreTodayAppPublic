import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

import '../support/test_database.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    final db = testDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('a setting is shown at once and saved', () async {
    await container.read(prefsProvider.future);
    final saving = container
        .read(prefsProvider.notifier)
        .set(AppPrefs.keyWeightUnit, 'lb');
    await container.pump();
    expect(container.read(prefsProvider).value!.weightUnit, WeightUnit.lb);
    await saving;
    final stored = await container.read(settingsRepositoryProvider).all();
    expect(stored, {AppPrefs.keyWeightUnit: 'lb'});
  });

  test('settings changed in quick succession all hold', () async {
    final prefs = container.read(prefsProvider.notifier);
    await Future.wait([
      prefs.set(AppPrefs.keyTimerStyle, 'mini'),
      prefs.set(AppPrefs.keyTimerBeep, 'end'),
      prefs.set(AppPrefs.keyTimerVibration, false),
    ]);
    final shown = container.read(prefsProvider).value!;
    expect(shown.timerStyle, TimerStyle.mini);
    expect(shown.timerBeep, TimerBeep.end);
    expect(shown.timerVibration, isFalse);
    final stored = AppPrefs.fromMap(
      await SettingsRepository(container.read(databaseProvider)).all(),
    );
    expect(stored.timerStyle, TimerStyle.mini);
    expect(stored.timerBeep, TimerBeep.end);
    expect(stored.timerVibration, isFalse);
  });

  test('settings load again after the data was replaced', () async {
    await container.read(prefsProvider.future);
    await container
        .read(settingsRepositoryProvider)
        .put(AppPrefs.keyThemeMode, 'dark');
    container.read(dataEpochProvider.notifier).bump();
    final prefs = await container.read(prefsProvider.future);
    expect(prefs.themeMode, AppThemeMode.dark);
  });
}
