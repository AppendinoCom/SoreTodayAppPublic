import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/routine_folders/routine_shelf.dart';
import 'providers.dart';
import 'routine_folder_repository.dart';
import 'routine_providers.dart';

final routineFolderRepositoryProvider = Provider(
  (ref) => RoutineFolderRepository(ref.watch(databaseProvider)),
);

/// The folders and where each routine stands among them. Stays current
/// like [routinesProvider].
final routineShelfProvider = StreamProvider<RoutineShelf>((ref) async* {
  ref.watch(dataEpochProvider);
  final folders = ref.watch(routineFolderRepositoryProvider);
  yield await folders.shelf();
  await for (final _ in ref.watch(routineRepositoryProvider).changes()) {
    yield await folders.shelf();
  }
});

/// The folder of each filed routine by the routine's id. A list without
/// the folders says it under the name: two of them may both have a
/// `Full Body #1`.
final routineFolderNamesProvider = Provider<Map<String, String>>(
  (ref) => ref.watch(routineShelfProvider).value?.folderNames ?? const {},
);

/// The folders collapsed on this device.
final collapsedFoldersProvider =
    AsyncNotifierProvider<CollapsedFolders, Set<String>>(CollapsedFolders.new);

class CollapsedFolders extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    ref.watch(dataEpochProvider);
    final stored = (await ref
        .watch(settingsRepositoryProvider)
        .all())[collapsedFoldersKey];
    return {
      if (stored is List)
        for (final id in stored)
          if (id is String) id,
    };
  }

  /// Opens a collapsed folder, collapses an open one.
  Future<void> toggle(String folderId) async {
    final now = {...await future};
    if (!now.remove(folderId)) now.add(folderId);
    state = AsyncData(now);
    await ref
        .read(settingsRepositoryProvider)
        .put(collapsedFoldersKey, now.isEmpty ? null : (now.toList()..sort()));
  }
}
