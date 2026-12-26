import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/editor/editor_parts.dart';
import 'workout_controller.dart';

/// The lifter's note on the whole workout, at its top: the note, or a
/// quiet way to write one. A finished workout looked back at shows a note
/// it has and nothing else.
class WorkoutNoteLine extends ConsumerWidget {
  const WorkoutNoteLine({
    required this.workoutId,
    required this.view,
    super.key,
  });

  final String workoutId;
  final WorkoutView view;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final text = await showWorkoutNoteSheet(
      context,
      initial: view.workout.note ?? '',
    );
    if (text == null) return;
    await ref.read(workoutProvider(workoutId).notifier).setNote(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final note = view.workout.note;
    if (note == null && view.isReadOnly) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: note == null ? Colors.transparent : c.card,
        borderRadius: BorderRadius.circular(AppRadii.option),
        child: InkWell(
          key: const ValueKey('workout_note'),
          borderRadius: BorderRadius.circular(AppRadii.option),
          onTap: view.isReadOnly ? null : () => _edit(context, ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sticky_note_2_outlined, size: 18, color: c.mu),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    note ?? l10n.workoutNoteAdd,
                    style: AppText.bodySm.copyWith(
                      color: note == null ? c.mu : c.tx,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The note of the routine or program day the workout is trained by, at
/// the top of the workout: read here, written in the routine's editor.
class PlanNoteLine extends StatelessWidget {
  const PlanNoteLine({required this.view, super.key});

  final WorkoutView view;

  @override
  Widget build(BuildContext context) {
    final note = (view.workout.plan ?? view.day)?.note;
    if (note == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      key: const ValueKey('plan_note'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '${l10n.rtRoutineNote} · ',
              style: AppText.caption.copyWith(
                color: c.mu,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: note),
          ],
        ),
        style: AppText.bodySm.copyWith(color: c.tx),
      ),
    );
  }
}

/// Asks for the workout's note. Gives back what was typed, trimmed and
/// possibly empty (which takes the note off); `null` when left.
Future<String?> showWorkoutNoteSheet(
  BuildContext context, {
  String initial = '',
}) =>
    showEditorSheet<String>(context, (context) => _NoteSheet(initial: initial));

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late String _text = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetForm(
      title: l10n.workoutNoteTitle,
      footer: FilledButton(
        key: const ValueKey('workout_note_save'),
        onPressed: () => Navigator.of(context).pop(_text.trim()),
        child: Text(l10n.workoutNoteSave),
      ),
      children: [
        DraftField(
          value: _text,
          hint: l10n.workoutNoteHint,
          maxLines: 6,
          autofocus: true,
          capitalization: TextCapitalization.sentences,
          onChanged: (text) => setState(() => _text = text),
        ),
      ],
    );
  }
}
