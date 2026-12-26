import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/notes/note_order.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../common/reorder_parts.dart';
import '../workout_controller.dart';
import '../workout_widgets.dart';

/// The lifter's notes on an exercise in their order, with a way to add,
/// rewrite, remove and (by a long press and a drag) reorder them.
Future<void> showNotesSheet(
  BuildContext context, {
  required String workoutId,
  required String exerciseId,
}) => showAppSheet<void>(
  context,
  (context) => _NotesSheet(workoutId: workoutId, exerciseId: exerciseId),
);

/// Writes a new note on an exercise, or rewrites [editing].
Future<void> showNoteEditor(
  BuildContext context, {
  required String workoutId,
  required String exerciseId,
  ExerciseNote? editing,
}) => showAppSheet<void>(
  context,
  (context) => _NoteEditor(
    workoutId: workoutId,
    exerciseId: exerciseId,
    editing: editing,
  ),
);

class _NotesSheet extends ConsumerStatefulWidget {
  const _NotesSheet({required this.workoutId, required this.exerciseId});

  final String workoutId;
  final String exerciseId;

  @override
  ConsumerState<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends ConsumerState<_NotesSheet> {
  /// The order the lifter just dragged the notes into, shown until it is
  /// saved, so a dropped note does not jump back meanwhile.
  List<ExerciseNote>? _dragged;

  Future<void> _move(List<ExerciseNote> notes, int from, int to) async {
    final ordered = movedNote(notes, from, to);
    setState(() => _dragged = ordered);
    await ref
        .read(workoutProvider(widget.workoutId).notifier)
        .orderNotes(widget.exerciseId, ordered);
    if (mounted) setState(() => _dragged = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = ref.watch(workoutProvider(widget.workoutId)).value;
    final notes =
        _dragged ?? view?.notes[widget.exerciseId] ?? const <ExerciseNote>[];
    return SheetFrame(
      title: l10n.notesTitle,
      subtitle: view?.exercises[widget.exerciseId]?.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                l10n.notesEmpty,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            )
          else
            Flexible(
              // A long press on a note picks it up; the first note is the
              // one the workout shows on the exercise.
              child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: notes.length,
                onReorderStart: feelPickUp,
                onReorderItem: (from, to) => _move(notes, from, to),
                proxyDecorator: liftDraggedRow,
                itemBuilder: (context, index) => Padding(
                  key: ValueKey(notes[index].createdAt),
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
                  child: LongPressToReorder(
                    index: index,
                    child: _NoteTile(
                      workoutId: widget.workoutId,
                      note: notes[index],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => showNoteEditor(
              context,
              workoutId: widget.workoutId,
              exerciseId: widget.exerciseId,
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.actionAddNote),
          ),
        ],
      ),
    );
  }
}

class _NoteTile extends ConsumerWidget {
  const _NoteTile({required this.workoutId, required this.note});

  final String workoutId;
  final ExerciseNote note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final position = note.position;
    final when = [
      formatDay(note.createdAt, l10n.localeName),
      if (position != null)
        l10n.notePosition(position.cycle, position.weekNumber),
      if (note.editedAt != null) l10n.noteEdited,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(AppRadii.option),
        border: Border.all(color: c.bd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(when, style: AppText.caption.copyWith(color: c.mu)),
                const SizedBox(height: 4),
                Text(note.text, style: AppText.bodyLg.copyWith(color: c.tx)),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.editNote,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.edit_outlined, size: 20, color: c.mu),
            onPressed: () => showNoteEditor(
              context,
              workoutId: workoutId,
              exerciseId: note.exerciseId,
              editing: note,
            ),
          ),
          IconButton(
            tooltip: l10n.deleteNote,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.delete_outline_rounded, size: 20, color: c.rd),
            onPressed: () async {
              final confirmed = await confirmAction(
                context,
                title: l10n.deleteNoteTitle,
                body: l10n.deleteNoteBody,
                confirmLabel: l10n.deleteNote,
                cancelLabel: l10n.sheetCancel,
              );
              if (!confirmed) return;
              await ref
                  .read(workoutProvider(workoutId).notifier)
                  .deleteNote(note);
            },
          ),
        ],
      ),
    );
  }
}

class _NoteEditor extends ConsumerStatefulWidget {
  const _NoteEditor({
    required this.workoutId,
    required this.exerciseId,
    this.editing,
  });

  final String workoutId;
  final String exerciseId;
  final ExerciseNote? editing;

  @override
  ConsumerState<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<_NoteEditor> {
  late final _text = TextEditingController(text: widget.editing?.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final navigator = Navigator.of(context);
    await ref
        .read(workoutProvider(widget.workoutId).notifier)
        .saveNote(widget.exerciseId, text, editing: widget.editing);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(workoutProvider(widget.workoutId)).value;
    return SheetFrame(
      title: widget.editing == null ? l10n.actionAddNote : l10n.editNote,
      subtitle: view?.exercises[widget.exerciseId]?.name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.noteHint),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.sheetSave)),
        ],
      ),
    );
  }
}
