import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:soretoday/data/auto_backup/backup_folder_access.dart';
import 'package:soretoday/domain/export/auto_backup.dart';

/// One file written to a backup folder.
typedef BackupWrite = ({String token, String fileName, String text});

/// The folder picker and the folder, in the test's hands.
class FakeBackupFolder implements BackupFolderAccess {
  /// What the lifter "picks"; `null` changes their mind.
  BackupFolder? toPick = const BackupFolder(token: 'folder-1', name: 'iCloud');

  /// Thrown by the next writes when set.
  Exception? failWith;

  /// Given back by a write as the renewed access.
  String? renewTo;

  /// When set, writes wait for it.
  Completer<void>? gate;

  final writes = <BackupWrite>[];

  @override
  Future<BackupFolder?> pick() async => toPick;

  @override
  Future<String?> write(String token, String fileName, Uint8List bytes) async {
    await gate?.future;
    final failure = failWith;
    if (failure != null) throw failure;
    writes.add((token: token, fileName: fileName, text: utf8.decode(bytes)));
    return renewTo;
  }
}
