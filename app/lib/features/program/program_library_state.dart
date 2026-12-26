import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/program_repository.dart';
import '../../data/providers.dart';

/// Every program on the device, the one in use first.
final programLibraryProvider = FutureProvider<List<StoredProgram>>((ref) {
  ref.watch(dataEpochProvider);
  return ref.watch(programRepositoryProvider).library();
});

final libraryControllerProvider = Provider(LibraryController.new);

/// Switching between programs and removing one. Either changes what every
/// screen shows, so the stored data counts as changed wholesale.
class LibraryController {
  LibraryController(this._ref);

  final Ref _ref;

  /// Makes a program the one to follow; the one followed until now keeps
  /// its cycle and log.
  Future<void> switchTo(String programId) async {
    await _ref
        .read(programRepositoryProvider)
        .switchTo(programId, at: _ref.read(clockProvider)());
    _ref.read(dataEpochProvider.notifier).bump();
  }

  /// Removes a program that is not in use. Returns `false` for the one
  /// that is.
  Future<bool> delete(String programId) async {
    try {
      await _ref.read(programRepositoryProvider).delete(programId);
    } on ProgramIsActive {
      return false;
    }
    _ref.read(dataEpochProvider.notifier).bump();
    return true;
  }
}
