import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/choices/choice_presets.dart';
import '../domain/model/choice_scale.dart';
import 'providers.dart';

/// The lists of values the lifter saved to pick from in any plan. They are
/// one setting ([savedScalesKey]), so they go with backups and sync like
/// the other settings.
final savedScalesProvider =
    AsyncNotifierProvider<SavedScalesController, List<ChoiceScale>>(
      SavedScalesController.new,
    );

class SavedScalesController extends AsyncNotifier<List<ChoiceScale>> {
  @override
  Future<List<ChoiceScale>> build() async {
    ref.watch(dataEpochProvider);
    final settings = await ref.watch(settingsRepositoryProvider).all();
    return savedScalesOf(settings[savedScalesKey]);
  }

  /// Keeps [scale] as [name], replacing a list of that name.
  Future<void> save(ChoiceScale scale, String name) async =>
      _store(withSavedScale(await future, scale, name));

  Future<void> delete(String name) async =>
      _store(withoutSavedScale(await future, name));

  Future<void> _store(List<ChoiceScale> saved) async {
    state = AsyncData(saved);
    await ref
        .read(settingsRepositoryProvider)
        .put(savedScalesKey, saved.isEmpty ? null : savedScalesJson(saved));
  }
}
