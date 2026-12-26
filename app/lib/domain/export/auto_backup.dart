/// The automatic backup: after each exercise the lifter finishes, and when
/// a workout ends, the whole backup is written over one file in a folder
/// they picked once (iCloud Drive, a folder on the phone, …).
///
/// The setup belongs to this phone: access to the folder is granted to
/// this install only, so it is never part of a backup.
library;

import '../calendar/lifter_calendar.dart';

/// The one file the automatic backup keeps writing over.
const autoBackupFileName = 'SoreToday-backup.json';

/// A folder the lifter picked. [token] is what the platform needs to reach
/// it again (an iOS bookmark, an Android tree URI); [name] is what they see.
class BackupFolder {
  const BackupFolder({required this.token, required this.name});

  final String token;
  final String name;

  BackupFolder withToken(String token) =>
      BackupFolder(token: token, name: name);
}

/// Why the last automatic backup did not get written.
enum AutoBackupProblem {
  /// The folder is gone or the app may no longer write to it.
  folderLost,

  /// Anything else; the next one may well work.
  failed,
}

/// Where automatic backups go and how the last one went.
class AutoBackupSetup {
  const AutoBackupSetup({this.folder, this.lastAt, this.problem});

  /// Reads the stored setup; anything unreadable is off.
  factory AutoBackupSetup.fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const AutoBackupSetup();
    final token = json['token'];
    final name = json['name'];
    if (token is! String || token.isEmpty) return const AutoBackupSetup();
    final lastAt = json['lastAt'];
    final problem = json['problem'];
    return AutoBackupSetup(
      folder: BackupFolder(token: token, name: name is String ? name : ''),
      lastAt: lastAt is String ? DateTime.tryParse(lastAt) : null,
      problem: AutoBackupProblem.values
          .where((value) => value.name == problem)
          .firstOrNull,
    );
  }

  /// The settings key the setup is stored under.
  static const key = 'autoBackup';

  /// `null` when automatic backups are off.
  final BackupFolder? folder;

  /// When the last backup was written.
  final DateTime? lastAt;

  /// Why the last try failed; `null` when it worked.
  final AutoBackupProblem? problem;

  bool get isOn => folder != null;

  /// `null` when off, so the setting is forgotten.
  Map<String, Object?>? toJson() {
    final folder = this.folder;
    if (folder == null) return null;
    return {
      'token': folder.token,
      'name': folder.name,
      if (lastAt case final at?) 'lastAt': at.toUtc().toIso8601String(),
      if (problem case final problem?) 'problem': problem.name,
    };
  }

  /// A backup was written at [at] (to [folder], whose access may have been
  /// renewed).
  AutoBackupSetup written(BackupFolder folder, DateTime at) =>
      AutoBackupSetup(folder: folder, lastAt: at);

  AutoBackupSetup failing(AutoBackupProblem problem) =>
      AutoBackupSetup(folder: folder, lastAt: lastAt, problem: problem);
}

/// Settings that describe this phone and are left out of every backup: the
/// automatic backup's folder, and the time zone and first weekday it syncs
/// (a backup put back on another phone takes that phone's).
bool isDeviceSetting(String key) =>
    key == AutoBackupSetup.key ||
    key == utcOffsetSetting ||
    key == firstWeekdaySetting ||
    // How far this device is with syncing says nothing on another.
    key.startsWith('sync.');
