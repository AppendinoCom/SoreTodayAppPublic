import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../data/routine_folder_providers.dart';
import '../../../../domain/routine_folders/shelf_rows.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../l10n/plan_texts_delegate.dart';
import '../../../common/choices/action_sheet.dart';
import '../../../common/choices/value_row.dart' show isLargeText;
import '../../../common/sentence_case.dart';
import '../../sharing/link_actions.dart';
import 'folder_actions.dart';
import '../../../coaching/coaching.dart';

enum _FolderAction { link, rename, delete }

/// A folder's heading: tap to collapse or open it, drag it by its handle,
/// rename or delete it from its menu.
class FolderHeading extends ConsumerWidget {
  const FolderHeading({
    required this.row,
    required this.reorderIndex,
    super.key,
  });

  final FolderRow row;
  final int reorderIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final folder = row.folder;
    // Folders are part of the plan, the coach's while one manages it.
    final managed = watchPlanManager(ref) != null;
    final count = Text(
      l10n.rtFolderCount(row.count),
      style: AppText.caption.copyWith(color: c.mu),
    );
    // Large text leaves no room for both in one line.
    final stacked = isLargeText(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () =>
              ref.read(collapsedFoldersProvider.notifier).toggle(folder.id),
          child: Row(
            children: [
              if (managed) const SizedBox(width: 8),
              if (!managed)
                ReorderableDragStartListener(
                  index: reorderIndex,
                  child: Semantics(
                    label: l10n.editDragHandle,
                    child: SizedBox(
                      width: 36,
                      height: 44,
                      child: Icon(Icons.drag_indicator_rounded, color: c.li),
                    ),
                  ),
                ),
              Semantics(
                button: true,
                label: row.collapsed
                    ? l10n.rtExpandFolder(l10n.routineName(folder.name))
                    : l10n.rtCollapseFolder(l10n.routineName(folder.name)),
                child: AnimatedRotation(
                  turns: row.collapsed ? -0.25 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(Icons.expand_more_rounded, color: c.mu),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.folder_rounded, size: 20, color: c.ac),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.routineName(folder.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                    if (stacked) count,
                  ],
                ),
              ),
              if (!stacked) ...[const SizedBox(width: 8), count],
              if (!managed)
                ActionSheetButton<_FolderAction>(
                  tooltip: l10n.rtFolderOptions,
                  title: l10n.routineName(folder.name),
                  onSelected: (action) => switch (action) {
                    _FolderAction.link => linkFolder(
                      context,
                      ref,
                      folder.id,
                      folder.name,
                    ),
                    _FolderAction.rename => renameFolder(context, ref, folder),
                    _FolderAction.delete => deleteFolder(context, ref, folder),
                  },
                  actions: () => [
                    if (row.count > 0)
                      SheetAction(
                        value: _FolderAction.link,
                        icon: Icons.qr_code_2_rounded,
                        label: l10n.linkShare,
                      ),
                    SheetAction(
                      value: _FolderAction.rename,
                      icon: Icons.edit_outlined,
                      label: l10n.rtRenameFolderAction,
                    ),
                    SheetAction(
                      value: _FolderAction.delete,
                      icon: Icons.delete_outline_rounded,
                      label: l10n.rtDeleteFolder,
                      isDestructive: true,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The heading of the routines in no folder.
class UnfiledHeading extends StatelessWidget {
  const UnfiledHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
      child: Text(
        AppLocalizations.of(context).rtNotInFolder.upperIn(context),
        style: AppText.eyebrow.copyWith(color: c.li),
      ),
    );
  }
}
