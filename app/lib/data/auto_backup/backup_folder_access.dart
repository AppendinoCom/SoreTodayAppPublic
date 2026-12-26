import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/export/auto_backup.dart';

/// The folder is gone, or the app may no longer write to it: the lifter
/// has to pick one again.
class BackupFolderLost implements Exception {
  const BackupFolderLost();
}

/// Picking a folder and writing files into it, kept across launches. On
/// iOS the folder may be in iCloud Drive; on Android anything the system's
/// folder picker offers.
abstract interface class BackupFolderAccess {
  /// Lets the lifter pick a folder; `null` when they changed their mind.
  Future<BackupFolder?> pick();

  /// Writes [bytes] to [fileName] in the folder of [token], over what is
  /// there. Gives a renewed token when the platform renewed the access,
  /// else `null`. Throws [BackupFolderLost] when the folder cannot be
  /// reached any more.
  Future<String?> write(String token, String fileName, Uint8List bytes);
}

final backupFolderAccessProvider = Provider<BackupFolderAccess>(
  (ref) => const ChannelBackupFolderAccess(),
);

/// [BackupFolderAccess] through the app's own native code
/// (ios/Runner/BackupFolder.swift, android/…/BackupFolder.kt).
class ChannelBackupFolderAccess implements BackupFolderAccess {
  const ChannelBackupFolderAccess();

  static const _channel = MethodChannel('soretoday/backup_folder');

  @override
  Future<BackupFolder?> pick() async {
    final picked = await _channel.invokeMapMethod<String, Object?>('pick');
    final token = picked?['token'];
    final name = picked?['name'];
    if (token is! String) return null;
    return BackupFolder(token: token, name: name is String ? name : '');
  }

  @override
  Future<String?> write(String token, String fileName, Uint8List bytes) async {
    try {
      return await _channel.invokeMethod<String>('write', {
        'token': token,
        'name': fileName,
        'bytes': bytes,
      });
    } on PlatformException catch (error) {
      if (error.code == 'no_access') throw const BackupFolderLost();
      rethrow;
    } on MissingPluginException {
      // A platform without the native side has no folder to write to.
      throw const BackupFolderLost();
    }
  }
}
