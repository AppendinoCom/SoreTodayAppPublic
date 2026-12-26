import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/routine_providers.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/plan/edit/day_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../editor/edit_session.dart';
import '../editor/routine_draft_editor.dart';
import '../../coaching/coaching.dart';
import '../../common/glass/glass.dart';

/// The routine of [routineId] as it is stored when its editor opens.
final _storedRoutineProvider = FutureProvider.autoDispose
    .family<Routine?, String>(
      (ref, routineId) => ref.watch(routineRepositoryProvider).find(routineId),
    );

/// The editor of a routine of the lifter's own: the same screen a day of a
/// program is edited on. Without [routineId] it makes a new routine, which
/// is stored when the lifter saves it and not before.
class RoutineEditorScreen extends ConsumerStatefulWidget {
  const RoutineEditorScreen({this.routineId, super.key});

  final String? routineId;

  @override
  ConsumerState<RoutineEditorScreen> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends ConsumerState<RoutineEditorScreen> {
  /// The routine a new one starts as; it keeps its id while it is edited.
  late final Routine _fresh = Routine(
    id: ref.read(editIdsProvider)(),
    name: '',
  );

  Future<DraftSave> _save(Routine draft) async {
    await ref
        .read(routineRepositoryProvider)
        .save(
          renameDay(draft, draft.name.trim()),
          at: ref.read(clockProvider)(),
        );
    return DraftSave.stored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.routineId;
    if (watchPlanManager(ref) != null) {
      return ManagedPlanScreen(
        title: id == null ? l10n.rtNewRoutine : l10n.rtEditRoutine,
      );
    }
    final stored = id == null ? null : ref.watch(_storedRoutineProvider(id));
    final opened = id == null ? _fresh : stored?.value;
    if (opened == null) {
      return PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(),
        body: Center(
          child: stored?.isLoading ?? false
              ? const CircularProgressIndicator()
              : Text(l10n.rtRoutineNotFound, style: AppText.bodyLg),
        ),
      );
    }
    return RoutineDraftEditor(
      opened: opened,
      texts: DraftEditorTexts(
        title: id == null ? l10n.rtNewRoutine : l10n.rtEditRoutine,
        nameLabel: l10n.rtRoutineName,
        nameHint: l10n.rtRoutineNameHint,
        saveLabel: l10n.actionSave,
        emptyBody: l10n.rtRoutineEmptyBody,
      ),
      onSave: _save,
    );
  }
}
