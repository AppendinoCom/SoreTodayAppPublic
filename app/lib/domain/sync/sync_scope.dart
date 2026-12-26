import '../cardio/cardio_clock_sync.dart';
import '../rest/rest_alerts_offer.dart';
import '../routine_folders/routine_shelf.dart';
import '../settings/app_prefs.dart';
import 'sync_collection.dart';

/// Settings that belong to the device, not to the lifter: how this phone
/// looks and sounds, when it reminds, and which library it holds. They are
/// never sent and a value from the server never overwrites them. Every
/// other setting, a new one included, follows the lifter to each device.
const deviceOnlySettings = {
  AppPrefs.keyThemeMode,
  AppPrefs.keyLanguage,
  // A language choice left behind by a build that still had one.
  'locale',
  AppPrefs.keyTimerBeep,
  AppPrefs.keyTimerVibration,
  AppPrefs.keyTimerLowersAudio,
  AppPrefs.keyKeepScreenAwake,
  AppPrefs.keyWorkoutReminder,
  AppPrefs.keyReminderMinutes,
  WellnessPrefs.keyCheckInReminder,
  WellnessPrefs.keyCheckInReminderMinutes,
  // The system's notification permission is this phone's.
  restAlertsAskedKey,
  collapsedFoldersKey,
  // `libraryVersionKey` of the data layer: which bundled library this
  // database holds.
  'library.version',
  // `GpsPrefs.key`: location access, and whether routes go in a backup,
  // are this phone's.
  'gps',
  // A cardio session's clock runs on this phone and its watch only.
  cardioClocksKey,
  // `planManagerKey` of the data layer: the server's answer about the
  // lifter's coach, kept for when this phone is offline.
  'coach.planManager',
  // How many clients the lifter coaches, as the server last said.
  'coach.clients',
  // `dataHomeKey` of the data layer: which server this phone signs in to
  // is this phone's choice (ADR 0003).
  'account.dataHome',
  // `erasuresOwedKey` of the data layer: what this phone still has to ask
  // the server to erase.
  'sync.erasures',
  // `AutoBackupSetup.key`: the folder this phone may write its backup to.
  'autoBackup',
  libraryChangesKey,
};

/// The library exercises the account holds a change of, as of the last
/// sync: a list of ids, kept on this device only.
const libraryChangesKey = 'sync.libraryChanges';

/// Whether a row of this device belongs on the server. [data] is the row
/// in its wire shape, `null` when it is deleted.
///
/// Left out are the device's own settings and the library exercises the
/// lifter never changed: those come with the app. A library exercise the
/// lifter changed (a video, a note, hidden) goes up, as in a backup; one
/// put back as it came is [isPlainLibraryExercise] again, and whoever knows
/// that the other side has the change must say so.
bool isSyncedRow(
  SyncCollection collection,
  String id,
  Map<String, Object?>? data,
) => switch (collection) {
  SyncCollection.settings => !deviceOnlySettings.contains(id),
  SyncCollection.exercises => data == null || !isPlainLibraryExercise(data),
  _ => true,
};

/// Whether an exercise is the library's, as it came with the app.
bool isPlainLibraryExercise(Map<String, Object?> data) =>
    data['source'] == 'library' &&
    data['video_url'] == null &&
    data['note'] == null &&
    data['is_archived'] != true;
