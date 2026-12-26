import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import 'exercise_card_header.dart';
import 'workout_controller.dart';

/// Groups [blocks] into rows of two; one that [isWide] has a row of its
/// own. The order stays: a block left alone before a wide one takes the
/// whole row too.
List<List<T>> pairedRows<T>(
  List<T> blocks, {
  required bool Function(T block) isWide,
}) {
  final rows = <List<T>>[];
  var isOpen = false;
  for (final block in blocks) {
    if (isWide(block)) {
      rows.add([block]);
      isOpen = false;
    } else if (isOpen) {
      rows.last.add(block);
      isOpen = false;
    } else {
      rows.add([block]);
      isOpen = true;
    }
  }
  return rows;
}

/// The exercises of a workout as a list to pick from, beside the open one.
class WorkoutExerciseList extends StatelessWidget {
  const WorkoutExerciseList({
    required this.view,
    required this.shown,
    required this.onPick,
    super.key,
  });

  final WorkoutView view;

  /// The key of the exercise the other pane shows.
  final String shown;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const ValueKey('workout_exercise_list'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
        boxShadow: context.shadows.card,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (final block in sheetBlocks(view.sheets))
              for (final (index, sheet) in block.indexed)
                _row(
                  context,
                  sheet,
                  block.length == 1
                      ? null
                      : (position: index + 1, total: block.length),
                ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, ExerciseSheet sheet, SupersetPlace? place) {
    final isShown = sheet.key == shown;
    return Semantics(
      selected: isShown,
      child: Ink(
        decoration: BoxDecoration(
          color: isShown ? context.c.acl : null,
          borderRadius: BorderRadius.circular(AppRadii.card - 4),
        ),
        child: ExerciseCardHeader(
          key: ValueKey('pick-${sheet.key}'),
          sheet: sheet,
          view: view,
          number: view.sheets.indexOf(sheet) + 1,
          isOpen: false,
          supersetPlace: place,
          onToggle: () => onPick(sheet.key),
          onOpenExercise: () => onPick(sheet.key),
          onAction: null,
        ),
      ),
    );
  }
}
