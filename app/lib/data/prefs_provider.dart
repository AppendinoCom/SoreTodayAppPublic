import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings/app_prefs.dart';
import 'providers.dart';
import 'wellness/readiness_answer_move.dart';

/// The lifter's settings, loaded once and kept current as they change.
/// Read with `ref.watch(prefsProvider).value ?? const AppPrefs()`.
final prefsProvider = AsyncNotifierProvider<PrefsController, AppPrefs>(
  PrefsController.new,
);

class PrefsController extends AsyncNotifier<AppPrefs> {
  @override
  Future<AppPrefs> build() async {
    ref.watch(dataEpochProvider);
    final settings = ref.watch(settingsRepositoryProvider);
    final stored = await settings.all();
    if (await moveReadinessChoices(settings, stored)) {
      return AppPrefs.fromMap(await settings.all());
    }
    return AppPrefs.fromMap(stored);
  }

  /// Changes one setting by its storage key (`AppPrefs.key…`) and saves it.
  /// Enums go by their `name`, the plates as `PlatesConfig.toJson()`.
  Future<void> set(String key, Object? value) => setAll({key: value});

  Future<void> setAll(Map<String, Object?> changes) async {
    final loaded = await future;
    // Shown at once; saving follows. Changes made in quick succession each
    // build on the one before, not on what was loaded.
    state = AsyncData((state.value ?? loaded).withChanges(changes));
    final repository = ref.read(settingsRepositoryProvider);
    for (final change in changes.entries) {
      await repository.put(change.key, change.value);
    }
  }
}
