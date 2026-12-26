import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/watch/watch_start.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_tips.dart';
import 'tips/tip_providers.dart';
import 'workout_controller.dart';

/// One set row of an open workout: the workout, the exercise and the set.
typedef SetStartRef = ({String workoutId, ExerciseSheet sheet, SetLine line});

/// What an empty row of an open workout starts from when the lifter
/// picked it on the watch (`WorkoutView.starts`): the same values the
/// watch shows (`setStartOf`). `null` where nothing was picked: the row
/// starts from its own reference, as before.
final pickedStartProvider = Provider.autoDispose.family<SetEntry?, SetStartRef>(
  (ref, key) {
    final source = ref.watch(
      workoutProvider(key.workoutId)
          .select((view) => view.value?.starts[key.sheet.key]),
    );
    if (source == null) return null;
    final tips = ref.watch(
      sheetTipsProvider((workoutId: key.workoutId, sheetKey: key.sheet.key)),
    );
    return setStartOf(
      key.sheet,
      key.line,
      tip: tipOfLine(tips, key.line),
      source: source,
    );
  },
);
