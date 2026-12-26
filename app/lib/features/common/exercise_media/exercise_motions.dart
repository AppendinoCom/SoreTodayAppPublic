import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/model/exercise.dart';
import '../../../drawn/drawn.dart';
import 'exercise_motion.dart';

export 'exercise_motion.dart';

/// The moving pictures this build brings along. Tests of the app itself put
/// their own here, so they hold whatever a build has.
final exerciseMotionsProvider = Provider<ExerciseMotions>(
  (ref) => exerciseMotions,
);

/// How [exercise] is done; `null` for none and until that is known.
ExerciseMotion? watchExerciseMotion(WidgetRef ref, Exercise exercise) =>
    ref.watch(exerciseMotionsProvider).watch(ref, exercise);
