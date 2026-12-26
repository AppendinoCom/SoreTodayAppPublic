import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../data/providers.dart';
import '../../../../data/routine_folder_providers.dart';
import '../../../../domain/routine_folders/routine_shelf.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../l10n/plan_texts_delegate.dart';
import '../../../common/sentence_case.dart';
import '../../editor/edit_session.dart';
import '../../run_actions.dart';

/// Asks for a name and makes a folder of it; returns its id, `null` when
/// the lifter backed out.
Future<String?> createFolder(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final name = await askFolderName(context, title: l10n.rtNewFolder);
  if (name == null) return null;
  final id = ref.read(editIdsProvider)();
  await ref
      .read(routineFolderRepositoryProvider)
      .create(id, name, at: ref.read(clockProvider)());
  return id;
}

Future<void> renameFolder(
  BuildContext context,
  WidgetRef ref,
  RoutineFolder folder,
) async {
  final l10n = AppLocalizations.of(context);
  final name = await askFolderName(
    context,
    title: l10n.rtRenameFolder,
    initial: folder.name,
  );
  if (name == null || name == folder.name) return;
  await ref
      .read(routineFolderRepositoryProvider)
      .rename(folder.id, name, at: ref.read(clockProvider)());
}

/// Deletes [folder] after asking; its routines stay, unfiled.
Future<void> deleteFolder(
  BuildContext context,
  WidgetRef ref,
  RoutineFolder folder,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await confirmAction(
    context,
    title: l10n.rtDeleteFolderTitle(l10n.routineName(folder.name)),
    body: l10n.rtDeleteFolderBody,
    confirmLabel: l10n.rtDeleteFolder,
    isDestructive: true,
  );
  if (confirmed) {
    await ref.read(routineFolderRepositoryProvider).delete(folder.id);
  }
}

/// Lets the lifter pick the folder for [routineId] (or a new one, or none)
/// and files it there, at the end.
Future<void> moveRoutineToFolder(
  BuildContext context,
  WidgetRef ref,
  String routineId,
) async {
  final shelf = await ref.read(routineShelfProvider.future);
  if (!context.mounted) return;
  final current = shelf.folderOf(routineId);
  final picked = await showModalBottomSheet<_Pick>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => _FolderPicker(shelf: shelf, current: current),
  );
  if (picked == null || !context.mounted) return;
  final folderId = switch (picked) {
    _NewFolder() => await createFolder(context, ref),
    _Folder(:final id) => id,
  };
  if (picked is _NewFolder && folderId == null) return;
  if (folderId == current) return;
  final repository = ref.read(routineFolderRepositoryProvider);
  await repository.save(
    (await repository.shelf()).moveToFolder(routineId, folderId),
  );
}

sealed class _Pick {
  const _Pick();
}

class _NewFolder extends _Pick {
  const _NewFolder();
}

class _Folder extends _Pick {
  const _Folder(this.id);

  final String? id;
}

class _FolderPicker extends StatelessWidget {
  const _FolderPicker({required this.shelf, required this.current});

  final RoutineShelf shelf;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget tile(String title, IconData icon, _Pick pick, {bool on = false}) =>
        ListTile(
          leading: Icon(icon, color: on ? c.ac : c.mu),
          title: Text(title),
          trailing: on ? Icon(Icons.check_rounded, color: c.ac) : null,
          onTap: () => Navigator.of(context).pop(pick),
        );
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              l10n.rtMoveToFolder.upperIn(context),
              style: AppText.eyebrow.copyWith(color: c.li),
            ),
          ),
          for (final folder in shelf.folders)
            tile(
              l10n.routineName(folder.name),
              Icons.folder_outlined,
              _Folder(folder.id),
              on: folder.id == current,
            ),
          tile(
            l10n.rtNoFolder,
            Icons.folder_off_outlined,
            const _Folder(null),
            on: current == null,
          ),
          tile(
            l10n.rtNewFolder,
            Icons.create_new_folder_outlined,
            const _NewFolder(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Asks for a folder's name; `null` when the lifter cancels.
Future<String?> askFolderName(
  BuildContext context, {
  required String title,
  String initial = '',
}) => showDialog<String>(
  context: context,
  useRootNavigator: true,
  builder: (context) => _FolderNameDialog(title: title, initial: initial),
);

class _FolderNameDialog extends StatefulWidget {
  const _FolderNameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_FolderNameDialog> createState() => _FolderNameDialogState();
}

class _FolderNameDialogState extends State<_FolderNameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirm() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('folder.name'),
        controller: _name,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.rtFolderName),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _confirm, child: Text(l10n.actionSave)),
      ],
    );
  }
}
