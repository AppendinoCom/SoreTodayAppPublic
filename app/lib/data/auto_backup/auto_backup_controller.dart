import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/export/auto_backup.dart';
import '../../domain/export/backup_codec.dart';
import '../export_service.dart';
import '../providers.dart';
import 'backup_folder_access.dart';

export '../../domain/export/auto_backup.dart';

final autoBackupProvider =
    AsyncNotifierProvider<AutoBackupController, AutoBackupSetup>(
      AutoBackupController.new,
    );

/// The automatic backup: where it goes, and writing it. Backups asked for
/// while one is being written are folded into one more write after it, so
/// a burst of finished exercises writes at most twice.
class AutoBackupController extends AsyncNotifier<AutoBackupSetup> {
  Completer<bool>? _current;
  bool _again = false;

  @override
  Future<AutoBackupSetup> build() async {
    ref.watch(dataEpochProvider);
    final stored = await ref.watch(settingsRepositoryProvider).all();
    return AutoBackupSetup.fromJson(stored[AutoBackupSetup.key]);
  }

  /// Lets the lifter pick the folder and writes the first backup there.
  /// `null` when they picked nothing; else whether the backup was written.
  Future<bool?> chooseFolder() async {
    final BackupFolder? folder;
    try {
      folder = await ref.read(backupFolderAccessProvider).pick();
    } on Exception {
      return false;
    }
    if (folder == null) return null;
    await _save(AutoBackupSetup(folder: folder));
    return backUpNow();
  }

  /// Stops the automatic backups; the last file stays where it is.
  Future<void> turnOff() => _save(const AutoBackupSetup());

  /// A workout moved on: writes a backup when they are on. Does not wait.
  void request() => unawaited(_requested());

  Future<void> _requested() async {
    if ((await future).isOn) await backUpNow();
  }

  /// Writes the backup now; whether it got written. Asked while one is
  /// being written, it answers with the write after that one.
  Future<bool> backUpNow() {
    final current = _current;
    if (current != null) {
      _again = true;
      return current.future;
    }
    final completer = _current = Completer<bool>();
    unawaited(_writeUntilCaughtUp(completer));
    return completer.future;
  }

  Future<void> _writeUntilCaughtUp(Completer<bool> completer) async {
    var written = false;
    do {
      _again = false;
      written = await _writeOnce();
    } while (_again && ref.mounted);
    _current = null;
    completer.complete(written);
  }

  Future<bool> _writeOnce() async {
    final folder = (await future).folder;
    if (folder == null) return false;
    final at = ref.read(clockProvider)();
    try {
      final backup = await ref
          .read(exportServiceProvider)
          .snapshot(at: at, health: false);
      final bytes = Uint8List.fromList(utf8.encode(encodeBackup(backup)));
      final renewed = await ref
          .read(backupFolderAccessProvider)
          .write(folder.token, autoBackupFileName, bytes);
      final reached = renewed == null ? folder : folder.withToken(renewed);
      await _update(folder, (setup) => setup.written(reached, at));
      return true;
    } on BackupFolderLost {
      await _update(folder, (s) => s.failing(AutoBackupProblem.folderLost));
    } on Exception {
      await _update(folder, (s) => s.failing(AutoBackupProblem.failed));
    }
    return false;
  }

  /// Applies [change] unless the lifter turned the backups off or picked
  /// another folder while [folder] was being written to.
  Future<void> _update(
    BackupFolder folder,
    AutoBackupSetup Function(AutoBackupSetup) change,
  ) async {
    if (!ref.mounted) return;
    final now = state.value ?? await future;
    if (now.folder?.token != folder.token) return;
    await _save(change(now));
  }

  Future<void> _save(AutoBackupSetup setup) async {
    // Loaded first, so the load does not land over the change.
    await future;
    state = AsyncData(setup);
    await ref
        .read(settingsRepositoryProvider)
        .put(AutoBackupSetup.key, setup.toJson());
  }
}
