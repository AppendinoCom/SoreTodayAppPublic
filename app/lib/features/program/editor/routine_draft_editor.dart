import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/day_edit.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../domain/plan/edit/superset_edit.dart';
import '../../../domain/progression/progression_rule.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/reorder_parts.dart';
import '../analysis/analysis_card.dart';
import '../analysis/analysis_subject.dart';
import 'day_slot_tile.dart';
import 'draft_editor_footer.dart';
import 'superset_card.dart';
import 'superset_sheet.dart';
import 'edit_session.dart';
import 'editor_parts.dart';
import 'progression_picker.dart';
import 'slot_sheet.dart';
import '../../common/glass/glass.dart';
import '../../common/unsaved_changes.dart';
import '../../common/notice/notice.dart';
import '../../exercises/exercise_form_sheet.dart';
import '../../../domain/model/effort_tracking.dart';
import '../../common/effort_shown.dart';
import 'effort_tracking_picker.dart';

/// How storing a draft went.
enum DraftSave {
  /// Stored: the editor closes.
  stored,

  /// The lifter backed out on the way: the editor stays as it is.
  cancelled,

  /// It could not be stored: the editor stays and says so.
  failed,
}

/// The words of the editor that differ between a day of a program and a
/// routine of its own.
class DraftEditorTexts {
  const DraftEditorTexts({
    required this.title,
    required this.nameLabel,
    required this.saveLabel,
    required this.emptyBody,
    this.nameHint,
  });

  final String title;
  final String nameLabel;
  final String? nameHint;
  final String saveLabel;

  /// What it means that the draft has no exercise yet.
  final String emptyBody;
}

/// The editor of a routine: its name and its exercises with their sets.
/// It works on a draft of its own; [onSave] decides where the draft goes,
/// so a day of a program and a standalone routine share the screen.
class RoutineDraftEditor extends ConsumerStatefulWidget {
  const RoutineDraftEditor({
    required this.opened,
    required this.texts,
    required this.onSave,
    this.isProgramDay = false,
    this.programEffort,
    super.key,
  });

  /// The draft is a day of a program, not a routine of its own: an
  /// exercise "follows the day".
  final bool isProgramDay;

  /// How the program of a day tracks effort; a standalone routine chooses
  /// for itself.
  final EffortTracking? programEffort;

  /// The routine as the editor opens it.
  final Routine opened;
  final DraftEditorTexts texts;

  /// Stores the draft. Called only for a named draft that differs from
  /// [opened].
  final Future<DraftSave> Function(Routine draft) onSave;

  @override
  ConsumerState<RoutineDraftEditor> createState() => _RoutineDraftEditorState();
}

class _RoutineDraftEditorState extends ConsumerState<RoutineDraftEditor> {
  /// The routine as the editor opened it, and as the lifter has it now.
  late final Routine _opened = widget.opened;
  late Routine _draft = _opened;
  var _showErrors = false;

  /// The superset held to be dragged, folded meanwhile ([SupersetCard]).
  String? _heldBlock;
  var _isSaving = false;

  bool get _isDirty =>
      jsonEncode(_draft.toJson()) != jsonEncode(_opened.toJson());

  Map<String, Exercise> get _exercises =>
      ref.read(exerciseCatalogueProvider).value ?? const {};

  void _edit(Routine routine) => setState(() => _draft = routine);

  /// Whether the plan being edited tracks effort, so its targets show.
  bool get _showsEffort => effortShownFor(
    ref,
    widget.isProgramDay ? widget.programEffort : _draft.effort,
  );

  /// Picks an exercise; for a replacement of [replacing], the list starts
  /// at that exercise's muscle group.
  Future<Exercise?> _pickExercise({Slot? replacing}) async {
    final muscle = _exercises[replacing?.exerciseId]?.primaryMuscles;
    final id = await context.push<String>(
      exercisePickerFor(muscle: muscle?.firstOrNull),
    );
    if (id == null) return null;
    // The catalogue is read again: the exercise may have just been made.
    final exercises = await ref.read(exerciseCatalogueProvider.future);
    return exercises[id] ?? Exercise(id: id, name: id);
  }

  Future<void> _add() async {
    final exercise = await _pickExercise();
    if (exercise == null || !mounted) return;
    _edit(
      addSlot(
        _draft,
        newSlot(
          id: ref.read(editIdsProvider)(),
          exerciseId: exercise.id,
          inputMode: exercise.inputMode ?? SetInputMode.numeric,
        ),
      ),
    );
  }

  Future<void> _replace(Slot slot) async {
    final exercise = await _pickExercise(replacing: slot);
    if (exercise == null || !mounted) return;
    _edit(
      updateSlot(
        _draft,
        withExercise(
          slot,
          exercise.id,
          inputMode: exercise.inputMode ?? SetInputMode.numeric,
        ),
      ),
    );
  }

  /// Opens the form of one of the lifter's own exercises. What is saved
  /// there is the exercise itself: its new name shows in every plan and
  /// workout, and the editor takes it with the catalogue it watches.
  Future<void> _editExercise(Exercise exercise) =>
      showExerciseForm(context, exercise: exercise);

  void _remove(Slot slot) {
    final l10n = AppLocalizations.of(context);
    final before = _draft;
    _edit(removeSlot(_draft, slot.id));
    showEditorMessage(
      context,
      l10n.editExerciseRemoved(_nameOf(slot)),
      onUndo: () {
        if (mounted) _edit(before);
      },
    );
  }

  String _nameOf(Slot slot) =>
      _exercises[slot.exerciseId]?.name ??
      AppLocalizations.of(context).unknownExercise;

  void _openSets(Slot slot) => showSlotSheet(
    context,
    slot: slot,
    exerciseName: _nameOf(slot),
    routineRule: _draft.progression,
    isProgramDay: widget.isProgramDay,
    showsEffort: _showsEffort,
    onChanged: (slot) => _edit(updateSlot(_draft, slot)),
  );

  /// The row of [block]: an exercise on its own or a superset's card.
  Widget _block(int index, SlotBlock block) {
    if (block.isSuperset) {
      return SupersetCard(
        index: index,
        members: block.slots,
        exercises: _exercises,
        nameOf: _nameOf,
        canGroup: canGroupWithNext(_draft, block.slots.last.id),
        onAction: (action) => _onSuperset(block, action),
        onMember: _onMember,
        onReorder: (from, to) =>
            _edit(moveInSuperset(_draft, block.slots[from].id, to)),
        isCompact: _heldBlock == block.key,
        onHold: (isHeld) =>
            setState(() => _heldBlock = isHeld ? block.key : null),
      );
    }
    final slot = block.slots.single;
    return DaySlotTile(
      index: index,
      slot: slot,
      name: _nameOf(slot),
      exercise: _exercises[slot.exerciseId],
      canGroup: canGroupWithNext(_draft, slot.id),
      onTap: () => _openSets(slot),
      onReplace: () => _replace(slot),
      onEditExercise: _editAction(slot),
      onRemove: () => _remove(slot),
      onGroup: () => _edit(groupWithNext(_draft, slot.id)),
      onUngroup: () => _edit(ungroup(_draft, slot.id)),
    );
  }

  VoidCallback? _editAction(Slot slot) => switch (_exercises[slot.exerciseId]) {
    final exercise? when exercise.canEdit => () => _editExercise(exercise),
    _ => null,
  };

  void _onSuperset(SlotBlock block, SupersetAction action) {
    final first = block.slots.first.id;
    switch (action) {
      case SupersetAction.sets:
        _openSuperset(first);
      case SupersetAction.add:
        _addToSuperset(first);
      case SupersetAction.group:
        _edit(groupWithNext(_draft, block.slots.last.id));
      case SupersetAction.unlink:
        _edit(unlinkSuperset(_draft, first));
      case SupersetAction.remove:
        final before = _draft;
        _edit(removeSuperset(_draft, first));
        showEditorMessage(
          context,
          AppLocalizations.of(context).editSupersetRemoved,
          onUndo: () {
            if (mounted) _edit(before);
          },
        );
    }
  }

  void _onMember(Slot slot, MemberAction action) => switch (action) {
    MemberAction.sets => _openSets(slot),
    MemberAction.replace => _replace(slot),
    MemberAction.editExercise => _editAction(slot)?.call(),
    MemberAction.takeOut => _edit(takeOutOfSuperset(_draft, slot.id)),
    MemberAction.remove => _remove(slot),
  };

  /// The rounds of the superset of [slotId], all its exercises at once.
  void _openSuperset(String slotId) => showSupersetSheet(
    context,
    members: supersetOf(_draft, slotId)?.slots ?? const [],
    nameOf: _nameOf,
    showsEffort: _showsEffort,
    onChanged: (members) => _edit(updateSlots(_draft, members)),
  );

  Future<void> _addToSuperset(String slotId) async {
    final exercise = await _pickExercise();
    if (exercise == null || !mounted) return;
    _edit(
      addToSuperset(
        _draft,
        slotId,
        newSlot(
          id: ref.read(editIdsProvider)(),
          exerciseId: exercise.id,
          inputMode: exercise.inputMode ?? SetInputMode.numeric,
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_draft.name.trim().isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    if (!_isDirty) return closeEditor(context);
    setState(() => _isSaving = true);
    final outcome = await widget.onSave(_draft);
    if (!mounted) return;
    if (outcome == DraftSave.stored) return closeEditor(context);
    setState(() => _isSaving = false);
    if (outcome == DraftSave.failed) {
      showEditorMessage(context, l10n.editCannotSave, kind: NoticeKind.error);
    }
  }

  /// Leaves the editor; with changes not saved, asks first whether to
  /// save them, drop them or stay.
  Future<void> _leave() async {
    if (!_isDirty) return closeEditor(context);
    switch (await askUnsavedChanges(context)) {
      case UnsavedChoice.keepEditing:
        return;
      case UnsavedChoice.save:
        return _save();
      case UnsavedChoice.discard:
        if (mounted) closeEditor(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final texts = widget.texts;
    // Names of exercises made in the picker arrive with the catalogue.
    ref.watch(exerciseCatalogueProvider);
    final blocks = slotBlocks(_draft);
    return PopScope(
      canPop: !_isDirty || _isSaving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          leading: IconButton(
            tooltip: l10n.editClose,
            onPressed: _leave,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            texts.title,
            style: AppText.cardTitleSm.copyWith(color: c.mu),
          ),
        ),
        body: Builder(
          // Below the scaffold: its context knows the room the bars take.
          builder: (context) => EffortShown(
            isShown: _showsEffort,
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24,
              ).underBars(context),
              buildDefaultDragHandles: false,
              itemCount: blocks.length,
              onReorderStart: feelPickUp,
              proxyDecorator: liftDraggedRow,
              onReorderItem: (from, to) => _edit(moveBlock(_draft, from, to)),
              onReorderEnd: (_) => setState(() => _heldBlock = null),
              header: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DraftField(
                      label: texts.nameLabel,
                      hint: texts.nameHint,
                      value: _draft.name,
                      autofocus: _opened.name.isEmpty,
                      errorText: _showErrors && _draft.name.trim().isEmpty
                          ? l10n.editNameRequired
                          : null,
                      onChanged: (text) => _edit(renameDay(_draft, text)),
                    ),
                    if (!widget.isProgramDay) ...[
                      const SizedBox(height: 12),
                      DraftField(
                        key: const ValueKey('routine_note_field'),
                        label: l10n.rtRoutineNote,
                        hint: l10n.rtRoutineNoteHint,
                        value: _draft.note ?? '',
                        maxLines: 3,
                        capitalization: TextCapitalization.sentences,
                        onChanged: (text) => _edit(_draft.withNote(text)),
                      ),
                    ],
                    const SizedBox(height: 12),
                    RoutineRuleTile(
                      rule: _draft.progression ?? ProgressionRule.none,
                      onChanged: (rule) =>
                          _edit(_draft.copyWith(progression: rule)),
                    ),
                    if (!_draft.isRest) ...[
                      const SizedBox(height: 12),
                      AnalysisCard(subject: RoutineSubject(_draft)),
                    ],
                  ],
                ),
              ),
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DraftEditorFooter(
                    isEmpty: _draft.isRest,
                    emptyBody: texts.emptyBody,
                    onAdd: _add,
                  ),
                  // A routine of its own chooses how it tracks effort; a
                  // day follows its program.
                  if (!widget.isProgramDay) ...[
                    const SizedBox(height: 24),
                    EffortTrackingPicker(
                      value: _draft.effort,
                      onChanged: (effort) => _edit(_draft.withEffort(effort)),
                    ),
                  ],
                ],
              ),
              itemBuilder: (context, index) => Padding(
                key: ValueKey(blocks[index].key),
                padding: const EdgeInsets.only(bottom: 10),
                child: _block(index, blocks[index]),
              ),
            ),
          ),
        ),
        bottomNavigationBar: EditorBar(
          children: [
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(texts.saveLabel),
            ),
          ],
        ),
      ),
    );
  }
}
