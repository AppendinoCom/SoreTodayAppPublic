import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs_provider.dart';
import '../../domain/library/movement.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/model/slot.dart';
import '../../domain/model/workout.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/effort.dart';
import '../../domain/cardio/cardio_progress.dart';
import 'cardio/cardio_next_steps.dart';
import 'cardio/cardio_phase_list.dart';
import 'cardio/cardio_set_row.dart';
import 'cardio/workout_cardio_panel.dart';
import 'exercise_card_intro.dart';
import 'exercise_card_logic.dart';
import 'exercise_card_sections.dart';
import 'set_column_heads.dart';
import 'set_row.dart';
import 'set_row_swipe.dart';
import 'sheets/notes_sheet.dart';
import 'tips/reference_action.dart';
import 'tips/tip_banner.dart';
import 'workout_controller.dart';
import 'workout_text.dart';

/// The open part of an exercise card: the plan's cue, the lifter's note,
/// last time, the sets and what to do next. Everything else the exercise
/// offers is in the card's menu.
class ExerciseCardBody extends ConsumerWidget {
  const ExerciseCardBody({
    required this.workoutId,
    required this.sheet,
    required this.view,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final notes = view.notes[sheet.exerciseId] ?? const <ExerciseNote>[];
    final isReadOnly = view.isReadOnly;
    // A session its timer runs has no set rows while it runs; once it has
    // run, a structured one shows its phases, never set rows.
    final phases = cardioPhasesOfSheet(sheet);
    final rows =
        phases == null &&
        (sheet.inputMode != SetInputMode.distance ||
            view.isFinished ||
            !runsByTimer(sheet));
    final showsPhases =
        phases != null && (view.isFinished || !runsByTimer(sheet));
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoachingCue(note: view.coachingNoteOf(sheet)),
          if (notes.isNotEmpty)
            OwnNoteLine(
              note: notes.first,
              onTap: () => showNotesSheet(
                context,
                workoutId: workoutId,
                exerciseId: sheet.exerciseId,
              ),
            ),
          LastTimeLine(workoutId: workoutId, sheet: sheet, view: view),
          if (!isReadOnly)
            ExerciseTipBanner(workoutId: workoutId, sheet: sheet),
          if (sheet.inputMode == SetInputMode.distance)
            WorkoutCardioPanel(workoutId: workoutId, sheet: sheet, view: view),
          if (rows && sheet.lines.isNotEmpty) ...[
            const SizedBox(height: 8),
            SetColumnHeads(
              inputMode: sheet.inputMode,
              unit: prefs.weightUnit,
              hasRirColumn: hasRirColumn(sheet),
              isBodyweight: isBodyweightExercise(
                view.exercises[sheet.exerciseId],
              ),
            ),
          ],
          if (rows) ..._sections(ref, prefs),
          if (showsPhases)
            CardioPhaseList(
              workoutId: workoutId,
              sheet: sheet,
              phases: phases,
              isReadOnly: isReadOnly,
            ),
          if (!isReadOnly) ReferenceAction(workoutId: workoutId, sheet: sheet),
          if (!isReadOnly && phases != null)
            CardioNextSteps(
              workoutId: workoutId,
              sheet: sheet,
              view: view,
              phases: phases,
            )
          else if (!isReadOnly)
            NextSteps(workoutId: workoutId, sheet: sheet, view: view),
        ],
      ),
    );
  }

  /// Each group of sets under its head.
  List<Widget> _sections(WidgetRef ref, AppPrefs prefs) {
    final isReadOnly = view.isReadOnly;
    final current = currentLineOf(sheet, isReadOnly: isReadOnly);
    final typeCounts = <SetType, int>{};
    // Sets are numbered as they stand: a set taken out leaves no gap.
    final numbers = <SetLine, int>{};
    for (final line in sheet.lines) {
      numbers[line] = typeCounts[line.type] ?? 0;
      typeCounts.update(line.type, (n) => n + 1, ifAbsent: () => 1);
    }
    return [
      for (final section in setSections(sheet.lines)) ...[
        SetSectionHead(
          workoutId: workoutId,
          sheet: sheet,
          view: view,
          lines: section,
          canAddSets: (prefs.allowExtraSets || view.isEditing) && !isReadOnly,
          isReadOnly: isReadOnly,
        ),
        for (final line in section)
          _row(
            ref,
            line,
            label: setLabel(
              line.type,
              numbers[line]!,
              ofType: typeCounts[line.type] ?? 1,
            ),
            unit: prefs.weightUnit,
            isCurrent: identical(line, current),
          ),
      ],
    ];
  }

  Widget _row(
    WidgetRef ref,
    SetLine line, {
    required String label,
    required WeightUnit unit,
    required bool isCurrent,
  }) {
    final row = _setRow(
      ref,
      line,
      label: label,
      unit: unit,
      isCurrent: isCurrent,
    );
    if (view.isReadOnly) return row;
    return SetRowSwipe(
      workoutId: workoutId,
      sheet: sheet,
      line: line,
      child: row,
    );
  }

  Widget _setRow(
    WidgetRef ref,
    SetLine line, {
    required String label,
    required WeightUnit unit,
    required bool isCurrent,
  }) {
    final controller = ref.read(workoutProvider(workoutId).notifier);
    final key = ValueKey('${line.type.name}-${line.index}');
    if (sheet.inputMode == SetInputMode.distance) {
      return CardioSetRow(
        key: key,
        sheet: sheet,
        line: line,
        label: label,
        workoutId: workoutId,
        hasRirColumn: hasRirColumn(sheet),
        isReadOnly: view.isReadOnly,
        isCurrent: isCurrent,
        onLog: (entry) => controller.logSet(sheet, line, entry),
        onUnlog: () => controller.removeSet(sheet, line),
      );
    }
    return SetRow(
      key: key,
      sheet: sheet,
      line: line,
      label: label,
      unit: unit,
      workoutId: workoutId,
      exercise: view.exercises[sheet.exerciseId],
      hasRirColumn: hasRirColumn(sheet),
      isReadOnly: view.isReadOnly,
      isCurrent: isCurrent,
      onLog: (entry) => controller.logSet(sheet, line, entry),
      onUnlog: () => controller.removeSet(sheet, line),
    );
  }
}
