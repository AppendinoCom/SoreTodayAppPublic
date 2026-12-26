import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/wellness/check_in_providers.dart';
import '../../data/wellness/wellness_providers.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/profile_sections.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auto_backup_row.dart';
import 'data_controller.dart';
import 'data_sheets.dart';
import 'settings_widgets.dart';
import '../common/notice/notice.dart';

/// Backup, import and deleting of the lifter's data.
class DataSection extends ConsumerWidget {
  const DataSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final task = ref.watch(dataControllerProvider);
    final controller = ref.read(dataControllerProvider.notifier);
    // Sleep and heart data are health data: say so where they leave.
    final health = ref.watch(wellnessDaysProvider).value?.isNotEmpty ?? false;
    final answers = ref.watch(checkInsProvider).value?.isNotEmpty ?? false;
    final note = health || answers ? '\n${l10n.wlExportNote}' : '';
    final focus = (ref.watch(prefsProvider).value ?? const AppPrefs()).focus;

    // A row shows a spinner while its own task runs; the others wait.
    Widget row(DataTask own, SettingsTile tile) => Dimmed(
      when: task != null && task != own,
      child: IgnorePointer(
        ignoring: task == own,
        child: task == own ? _busy(tile) : tile,
      ),
    );

    return SettingsGroup(
      label: l10n.settingsGroupData,
      children: [
        // The share sheet of a tablet points at the row it came from.
        Builder(
          builder: (rowContext) => row(
            DataTask.exporting,
            SettingsTile(
              key: const ValueKey('data_export'),
              icon: Icons.ios_share_rounded,
              color: c.ac,
              tint: c.acl,
              title: l10n.settingsDataExport,
              subtitle: '${l10n.settingsDataExportHint}$note',
              onTap: () => _export(rowContext, controller),
            ),
          ),
        ),
        const AutoBackupRow(),
        Builder(
          builder: (rowContext) => row(
            DataTask.exportingCsv,
            SettingsTile(
              key: const ValueKey('data_export_csv'),
              icon: Icons.table_chart_outlined,
              color: c.ac,
              tint: c.acl,
              title: l10n.settingsDataExportCsv,
              subtitle: '${l10n.settingsDataExportCsvHint}$note',
              onTap: () => _exportCsv(rowContext, controller),
            ),
          ),
        ),
        row(
          DataTask.importing,
          SettingsTile(
            key: const ValueKey('data_import'),
            icon: Icons.file_download_outlined,
            color: c.bl,
            tint: c.bll,
            title: l10n.settingsDataImport,
            subtitle: l10n.settingsDataImportHint,
            onTap: () => _import(context, controller),
          ),
        ),
        // Opens its own flow; the import itself runs in its own screen. It
        // brings workouts only: hidden in Wellness focus.
        if (focus.showsForeignImport)
          Dimmed(
            when: task != null,
            child: SettingsTile(
              key: const ValueKey('data_import_foreign'),
              icon: Icons.move_to_inbox_outlined,
              color: c.gr,
              tint: c.grl,
              title: l10n.extRowTitle,
              subtitle: l10n.extRowHint,
              onTap: task != null
                  ? null
                  : () => context.push(importSourcesRoute),
            ),
          ),
        row(
          DataTask.deletingHistory,
          SettingsTile(
            key: const ValueKey('data_delete_history'),
            icon: Icons.history_toggle_off_rounded,
            color: c.rd,
            tint: c.rdl,
            title: l10n.settingsDataDeleteHistory,
            subtitle: l10n.settingsDataDeleteHistoryHint,
            onTap: () => _delete(context, controller, ResetScope.history),
          ),
        ),
        row(
          DataTask.deletingEverything,
          SettingsTile(
            key: const ValueKey('data_delete_everything'),
            icon: Icons.delete_outline_rounded,
            color: c.rd,
            tint: c.rdl,
            title: l10n.settingsDataDeleteEverything,
            subtitle: l10n.settingsDataDeleteEverythingHint,
            titleColor: c.rd,
            onTap: () => _delete(context, controller, ResetScope.everything),
          ),
        ),
      ],
    );
  }

  /// The same row with a spinner where its chevron was.
  Widget _busy(SettingsTile tile) => SettingsTile(
    icon: tile.icon,
    color: tile.color,
    tint: tile.tint,
    title: tile.title,
    subtitle: tile.subtitle,
    titleColor: tile.titleColor,
    trailing: const SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    ),
  );

  Future<void> _export(BuildContext context, DataController controller) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final shared = await controller.exportBackup(origin: _originOf(context));
    if (!shared) notices.error(l10n.settingsDataExportFailed);
  }

  Future<void> _exportCsv(
    BuildContext context,
    DataController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final outcome = await controller.exportCsv(origin: _originOf(context));
    switch (outcome) {
      case CsvExportOutcome.shared:
        return;
      case CsvExportOutcome.nothingToExport:
        notices.info(l10n.settingsDataExportCsvEmpty);
      case CsvExportOutcome.failed:
        notices.error(l10n.settingsDataExportFailed);
    }
  }

  /// Where the share sheet of a tablet points: the row it came from.
  Rect? _originOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _import(BuildContext context, DataController controller) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final outcome = await controller.importFromFile();
    if (outcome == null) return;
    if (outcome is ImportFailed) {
      notices.error(switch (outcome.problem) {
        ImportProblem.notRecognised => l10n.settingsDataImportNotRecognised,
        ImportProblem.newerVersion => l10n.settingsDataImportNewer,
        ImportProblem.damaged => l10n.settingsDataImportDamaged,
        ImportProblem.failed => l10n.settingsDataImportFailed,
      });
      return;
    }
    if (context.mounted) await showImportResult(context, outcome);
  }

  Future<void> _delete(
    BuildContext context,
    DataController controller,
    ResetScope scope,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final isEverything = scope == ResetScope.everything;
    final confirmed = await confirmDeletion(
      context,
      title: isEverything
          ? l10n.settingsDataDeleteEverythingTitle
          : l10n.settingsDataDeleteHistoryTitle,
      body: isEverything
          ? l10n.settingsDataDeleteEverythingBody
          : l10n.settingsDataDeleteHistoryBody,
    );
    if (!confirmed) return;
    final deleted = await controller.reset(scope);
    if (!deleted) return notices.error(l10n.settingsDataDeleteFailed);
    notices.show(
      isEverything
          ? l10n.settingsDataEverythingDeleted
          : l10n.settingsDataHistoryDeleted,
    );
  }
}
