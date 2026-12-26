import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/auto_backup/auto_backup_controller.dart';
import '../../data/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/action_sheet.dart';
import '../common/notice/notice.dart';
import '../common/proposal_day.dart' show healthStoreName;
import 'settings_widgets.dart';

enum _Action { backUpNow, changeFolder, turnOff }

/// Settings → Data: the automatic backup to a folder the lifter picked
/// (iCloud Drive on an iPhone).
class AutoBackupRow extends ConsumerWidget {
  const AutoBackupRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final setup =
        ref.watch(autoBackupProvider).value ?? const AutoBackupSetup();
    final hasProblem = setup.isOn && setup.problem != null;
    return SettingsTile(
      key: const ValueKey('data_auto_backup'),
      icon: Icons.cloud_upload_outlined,
      color: hasProblem ? c.rd : c.ac,
      tint: hasProblem ? c.rdl : c.acl,
      title: l10n.settingsAutoBackup,
      subtitle: _subtitle(context, ref, setup),
      onTap: () =>
          setup.isOn ? _manage(context, ref, setup) : _choose(context, ref),
    );
  }

  String _subtitle(BuildContext context, WidgetRef ref, AutoBackupSetup setup) {
    final l10n = AppLocalizations.of(context);
    final folder = setup.folder;
    final store = healthStoreName(l10n);
    if (folder == null) return l10n.settingsAutoBackupOffHint(store);
    final name = _nameOf(l10n, folder);
    switch (setup.problem) {
      case AutoBackupProblem.folderLost:
        return l10n.settingsAutoBackupFolderLost(name);
      case AutoBackupProblem.failed:
        return l10n.settingsAutoBackupFailed(name);
      case null:
        final lastAt = setup.lastAt;
        if (lastAt == null) return l10n.settingsAutoBackupOnHint(name, store);
        final now = ref.read(clockProvider)();
        return l10n.settingsAutoBackupLastSaved(
          name,
          store,
          _when(context, lastAt.toLocal(), now),
        );
    }
  }

  /// The time alone today, the day and time before.
  String _when(BuildContext context, DateTime at, DateTime now) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateUtils.isSameDay(at, now);
    final day = today ? '' : '${DateFormat.MMMd(locale).format(at)}, ';
    return '$day${DateFormat.Hm(locale).format(at)}';
  }

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final controller = ref.read(autoBackupProvider.notifier);
    final written = await controller.chooseFolder();
    if (written == null) return;
    final folder = ref.read(autoBackupProvider).value?.folder;
    if (folder == null) return notices.error(l10n.settingsAutoBackupNoFolder);
    final name = _nameOf(l10n, folder);
    if (written) return notices.show(l10n.settingsAutoBackupTurnedOn(name));
    notices.error(l10n.settingsAutoBackupNotSaved(name));
  }

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    AutoBackupSetup setup,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final controller = ref.read(autoBackupProvider.notifier);
    final action = await showActionSheet<_Action>(
      context,
      title: l10n.settingsAutoBackup,
      actions: [
        SheetAction(
          value: _Action.backUpNow,
          label: l10n.settingsAutoBackupNow,
          icon: Icons.backup_outlined,
        ),
        SheetAction(
          value: _Action.changeFolder,
          label: l10n.settingsAutoBackupChangeFolder,
          icon: Icons.folder_open_outlined,
        ),
        SheetAction(
          value: _Action.turnOff,
          label: l10n.settingsAutoBackupTurnOff,
          icon: Icons.cloud_off_outlined,
          isDestructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _Action.backUpNow:
        final name = _nameOf(l10n, setup.folder);
        final written = await controller.backUpNow();
        written
            ? notices.show(l10n.settingsAutoBackupSaved(name))
            : notices.error(l10n.settingsAutoBackupNotSaved(name));
      case _Action.changeFolder:
        await _choose(context, ref);
      case _Action.turnOff:
        await controller.turnOff();
        notices.show(l10n.settingsAutoBackupTurnedOff);
    }
  }

  String _nameOf(AppLocalizations l10n, BackupFolder? folder) {
    final name = folder?.name.trim() ?? '';
    return name.isEmpty ? l10n.settingsAutoBackupSomeFolder : name;
  }
}
