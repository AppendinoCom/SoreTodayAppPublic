import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme.dart';
import '../../../../data/routine_folder_providers.dart';
import '../../../../data/routine_repository.dart';
import '../../../../domain/routine_folders/routine_shelf.dart';
import '../../../../domain/routine_folders/shelf_rows.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../routine_card.dart';
import 'folder_actions.dart';
import 'folder_heading.dart';
import '../../../common/glass/glass.dart';
import '../../../coaching/coaching.dart';

/// The lifter's routines in their folders: drag a routine or a folder to
/// put it elsewhere, tap a folder's heading to collapse it. Self-contained,
/// so the screen that shows routines only places it.
class RoutineShelfList extends ConsumerStatefulWidget {
  const RoutineShelfList({required this.routines, this.at, super.key});

  /// Every routine, as stored.
  final List<StoredRoutine> routines;

  /// The folder or the routine to scroll to once it is in the list: one
  /// that was just added.
  final String? at;

  @override
  ConsumerState<RoutineShelfList> createState() => _RoutineShelfListState();
}

class _RoutineShelfListState extends ConsumerState<RoutineShelfList> {
  /// The shelf as it was just dragged, until the stored one catches up.
  RoutineShelf? _dragged;
  RoutineShelf? _draggedFrom;

  final _scroll = ScrollController();

  /// The row the list opens at ([RoutineShelfList.at]).
  final _target = GlobalKey();
  bool _opened = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _isTarget(ShelfRow row) => switch (row) {
    FolderRow(:final folder) => folder.id == widget.at,
    RoutineRow(:final routineId) => routineId == widget.at,
    UnfiledRow() => false,
  };

  /// Scrolls to the target. The list builds only what is near, so it goes
  /// down a screen at a time until the row is there.
  Future<void> _openAtTarget() async {
    while (mounted && _scroll.hasClients) {
      if (_target.currentContext case final row? when row.mounted) {
        return revealUnderBars(row);
      }
      final position = _scroll.position;
      if (position.pixels >= position.maxScrollExtent) return;
      position.jumpTo(
        (position.pixels + position.viewportDimension).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  RoutineShelf _shelf(RoutineShelf stored) {
    final dragged = _dragged;
    if (dragged == null || _draggedFrom == stored) return dragged ?? stored;
    _dragged = null;
    return stored;
  }

  Future<void> _move(
    RoutineShelf shelf,
    List<ShelfRow> rows,
    int from,
    int to,
  ) async {
    final moved = moveShelfRow(shelf, rows, from, to);
    if (moved == shelf) return;
    setState(() {
      _dragged = moved;
      _draggedFrom = shelf;
    });
    await ref.read(routineFolderRepositoryProvider).save(moved);
  }

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(routineShelfProvider).value;
    final collapsed = ref.watch(collapsedFoldersProvider).value ?? const {};
    final byId = {for (final r in widget.routines) r.routine.id: r};
    if (stored == null) return const Center(child: CircularProgressIndicator());
    final shelf = _shelf(stored);
    final rows = [
      for (final row in shelfRows(shelf, collapsed))
        if (row is! RoutineRow || byId.containsKey(row.routineId)) row,
    ];
    if (!_opened && rows.any(_isTarget)) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAtTarget());
    }
    return ReorderableListView.builder(
      scrollController: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28).underBars(context),
      buildDefaultDragHandles: false,
      header: const ManagedPlanNote(padding: EdgeInsets.only(bottom: 12)),
      itemCount: rows.length,
      onReorderItem: (from, to) => _move(shelf, rows, from, to),
      footer: _Footer(showHint: widget.routines.length > 1),
      itemBuilder: (context, index) {
        final row = rows[index];
        return KeyedSubtree(
          key: ValueKey(row.key),
          child: KeyedSubtree(
            key: _isTarget(row) ? _target : null,
            child: switch (row) {
              FolderRow() => FolderHeading(row: row, reorderIndex: index),
              UnfiledRow() => const UnfiledHeading(),
              RoutineRow(:final routineId) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RoutineCard(
                  entry: byId[routineId]!,
                  reorderIndex: index,
                  onMoveToFolder: () =>
                      moveRoutineToFolder(context, ref, routineId),
                ),
              ),
            },
          ),
        );
      },
    );
  }
}

class _Footer extends ConsumerWidget {
  const _Footer({required this.showHint});

  final bool showHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (watchPlanManager(ref) != null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHint)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 12),
            child: Text(
              l10n.rtFoldersHint,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push(routineEditorRoute()),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(l10n.rtNewRoutine),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('routines.newFolder'),
                onPressed: () => createFolder(context, ref),
                icon: const Icon(Icons.create_new_folder_outlined, size: 20),
                label: Text(l10n.rtNewFolder),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
