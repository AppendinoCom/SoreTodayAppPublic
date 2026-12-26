import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/model/workout.dart';
import '../../domain/notes/note_order.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_providers.dart';

/// The lifter's own notes on an exercise: the one a workout shows on top,
/// the others behind "show all"; a note opens for editing, a button adds
/// one (first, so it is the one a workout shows).
class ExerciseNotesSection extends ConsumerStatefulWidget {
  const ExerciseNotesSection({required this.exerciseId, super.key});

  final String exerciseId;

  @override
  ConsumerState<ExerciseNotesSection> createState() =>
      _ExerciseNotesSectionState();
}

class _ExerciseNotesSectionState extends ConsumerState<ExerciseNotesSection> {
  var _showsAll = false;

  Future<void> _edit([ExerciseNote? note]) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) =>
          _NoteSheet(exerciseId: widget.exerciseId, note: note),
    );
    if (changed ?? false) ref.invalidate(exerciseNotesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final notes =
        ref.watch(exerciseNotesProvider(widget.exerciseId)).value ?? const [];
    final shown = _showsAll ? notes : notes.take(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.exNotes,
          trailing: TextButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.exAddNote),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ),
        if (notes.isEmpty)
          StatsCard(
            onTap: _edit,
            child: Row(
              children: [
                Icon(Icons.edit_note_rounded, color: c.li),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.exNoNotes,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ),
              ],
            ),
          ),
        for (final (index, note) in shown.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
            child: _NoteCard(
              note: note,
              isFirst: index == 0,
              onTap: () => _edit(note),
            ),
          ),
        if (notes.length > 1)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _showsAll = !_showsAll),
              child: Text(
                _showsAll ? l10n.exShowLess : l10n.exShowAllNotes(notes.length),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.isFirst,
    required this.onTap,
  });

  final ExerciseNote note;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final position = note.position;
    final when = [
      formatLongDay(note.createdAt, l10n.localeName),
      if (position != null) positionLabel(l10n, position),
      if (note.editedAt != null) l10n.exNoteEdited,
    ].join(' · ');
    return StatsCard(
      onTap: onTap,
      color: isFirst ? c.aml : null,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(note.text, style: AppText.bodyLg.copyWith(color: c.tx)),
          const SizedBox(height: 6),
          Text(when, style: AppText.caption.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}

/// Writes a new note or edits [note]; pops `true` when something changed.
class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({required this.exerciseId, this.note});

  final String exerciseId;
  final ExerciseNote? note;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> {
  late final _text = TextEditingController(text: widget.note?.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    final old = widget.note;
    if (text.isEmpty || text == old?.text) {
      Navigator.of(context).pop(false);
      return;
    }
    final now = ref.read(clockProvider)();
    final note = ExerciseNote(
      exerciseId: widget.exerciseId,
      text: text,
      createdAt: old?.createdAt ?? now,
      editedAt: old == null ? null : now,
      position: old?.position,
      sortOrder: old?.sortOrder,
    );
    final repository = ref.read(exerciseRepositoryProvider);
    if (old != null) {
      await repository.saveNotes([note]);
    } else {
      final stored = await ref.read(
        exerciseNotesProvider(widget.exerciseId).future,
      );
      final added = addNoteFirst(stored, note);
      await repository.addNote(added.note, added.placed);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    await ref.read(exerciseRepositoryProvider).deleteNote(widget.note!);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isNew = widget.note == null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isNew ? l10n.exAddNote : l10n.exEditNote,
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _text,
                autofocus: true,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.exNoteHint),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
              if (!isNew)
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: c.rd),
                  child: Text(l10n.exDeleteNote),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
