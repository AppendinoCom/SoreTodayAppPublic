import 'dart:convert';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/csv_export_service.dart';
import '../../data/data_reset_service.dart';
import '../../data/export_service.dart';
import '../../data/legacy_import_service.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/export/app_backup.dart';
import '../../domain/export/backup_codec.dart';
import '../../domain/onboarding/onboarding_profile.dart';
import '../../domain/settings/legacy_settings.dart';
import 'data_files.dart';

/// What the app is doing with the lifter's data right now.
enum DataTask {
  exporting,
  exportingCsv,
  importing,
  deletingHistory,
  deletingEverything,
}

/// How a CSV export ended.
enum CsvExportOutcome { shared, nothingToExport, failed }

/// How much of the data a reset takes.
enum ResetScope { history, everything }

enum ImportProblem { notRecognised, newerVersion, damaged, failed }

/// How an import ended.
sealed class ImportOutcome {
  const ImportOutcome();
}

/// A backup of this app was put back.
class BackupImported extends ImportOutcome {
  const BackupImported(this.summary);

  final BackupSummary summary;
}

/// An export of the old SoreToday app came in.
class LegacyImported extends ImportOutcome {
  const LegacyImported(this.summary, {required this.settingCount});

  final LegacyImportSummary summary;

  /// How many of the old app's settings were taken over.
  final int settingCount;
}

class ImportFailed extends ImportOutcome {
  const ImportFailed(this.problem);

  final ImportProblem problem;
}

final dataControllerProvider = NotifierProvider<DataController, DataTask?>(
  DataController.new,
);

/// Export, import and reset of everything the app holds. The state is the
/// task under way, `null` when idle; one task runs at a time.
class DataController extends Notifier<DataTask?> {
  @override
  DataTask? build() => null;

  /// Writes a backup and opens the share sheet with it; `false` when that
  /// did not work.
  Future<bool> exportBackup({Rect? origin}) =>
      _run(DataTask.exporting, () async {
        final directory = await ref.read(backupDirectoryProvider)();
        final file = await ref
            .read(exportServiceProvider)
            .writeBackupFile(directory, at: ref.read(clockProvider)());
        await ref.read(shareFileProvider)(file, origin: origin);
        return true;
      }, orElse: false);

  /// Writes the CSV files and opens the share sheet with them.
  Future<CsvExportOutcome> exportCsv({Rect? origin}) =>
      _run(DataTask.exportingCsv, () async {
        final directory = await ref.read(backupDirectoryProvider)();
        final file = await ref
            .read(csvExportServiceProvider)
            .writeExport(directory, at: ref.read(clockProvider)());
        if (file == null) return CsvExportOutcome.nothingToExport;
        await ref.read(shareFileProvider)(file, origin: origin);
        return CsvExportOutcome.shared;
      }, orElse: CsvExportOutcome.failed);

  /// Takes in a file the lifter picks: a backup of this app or an export
  /// of the old one. `null` when they picked nothing.
  Future<ImportOutcome?> importFromFile() async {
    if (state != null) return null;
    final String? source;
    try {
      source = await ref.read(pickDataFileProvider)();
    } on Exception {
      return const ImportFailed(ImportProblem.failed);
    }
    if (source == null) return null;
    final text = source;
    return _run(DataTask.importing, () async {
      final outcome = await _import(text);
      if (outcome is! ImportFailed) await _markHistoryBroughtAlong();
      ref.read(dataEpochProvider.notifier).bump();
      return outcome;
    }, orElse: const ImportFailed(ImportProblem.failed));
  }

  /// Deletes for good; `false` when nothing was deleted.
  Future<bool> reset(ResetScope scope) => _run(
    switch (scope) {
      ResetScope.history => DataTask.deletingHistory,
      ResetScope.everything => DataTask.deletingEverything,
    },
    () async {
      final service = ref.read(dataResetServiceProvider);
      await switch (scope) {
        ResetScope.history => service.deleteHistory(),
        ResetScope.everything => service.deleteEverything(),
      };
      ref.read(dataEpochProvider.notifier).bump();
      return true;
    },
    orElse: false,
  );

  Future<ImportOutcome> _import(String source) async {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      return const ImportFailed(ImportProblem.notRecognised);
    }
    try {
      return isBackupDocument(json)
          ? await _restoreBackup(json)
          : await _importLegacy(source, json);
    } on NotALegacyExport {
      return const ImportFailed(ImportProblem.notRecognised);
    } on BackupFormatException catch (error) {
      return ImportFailed(switch (error.problem) {
        BackupProblem.notABackup => ImportProblem.notRecognised,
        BackupProblem.newerVersion => ImportProblem.newerVersion,
        BackupProblem.damaged => ImportProblem.damaged,
      });
    }
  }

  /// Today's "Get started" list and the import offer count the history as
  /// brought along, also after a restore of a backup made before that
  /// answer existed.
  Future<void> _markHistoryBroughtAlong() async {
    final settings = ref.read(settingsRepositoryProvider);
    final current = (await settings.all())[OnboardingProfile.keyHistory];
    if (current == HistorySource.imported.name) return;
    await settings.put(
      OnboardingProfile.keyHistory,
      HistorySource.imported.name,
    );
  }

  Future<ImportOutcome> _restoreBackup(Object? json) async {
    final backup = backupFromJson(json);
    await ref.read(exportServiceProvider).restore(backup);
    return BackupImported(backup.summary);
  }

  Future<ImportOutcome> _importLegacy(String source, Object? json) async {
    final summary = await ref
        .read(legacyImportServiceProvider)
        .importExport(source, at: ref.read(clockProvider)());
    final settings = json is Map<String, Object?>
        ? legacySettingsChanges(json)
        : const <String, Object?>{};
    await ref.read(prefsProvider.notifier).setAll(settings);
    return LegacyImported(summary, settingCount: settings.length);
  }

  /// Runs [work] as [task] unless another task is under way; a failure
  /// gives [orElse].
  Future<T> _run<T>(
    DataTask task,
    Future<T> Function() work, {
    required T orElse,
  }) async {
    if (state != null) return orElse;
    state = task;
    try {
      return await work();
    } on Exception {
      return orElse;
    } finally {
      state = null;
    }
  }
}
