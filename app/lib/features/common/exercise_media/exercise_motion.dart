import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/model/exercise.dart';

/// The seam between this app and the moving pictures of exercises a build
/// of it brings along. The app knows these types and the one file that
/// fills them, `lib/drawn/drawn.dart`; where they come from it never asks.
abstract interface class ExerciseMotions {
  /// How [exercise] is done; `null` for none and until that is known.
  ExerciseMotion? watch(WidgetRef ref, Exercise exercise);
}

/// How one exercise is done, to be seen. Both pictures fill the room they
/// are given.
abstract interface class ExerciseMotion {
  /// One moment of it, for a list. Nothing in it moves.
  Widget still();

  /// The whole of it, over and over. A tap stops it and lets it go on;
  /// with reduced motion on the device it stands still until tapped.
  Widget moving({Key? key});
}

/// A build that brings none: an exercise shows the still of its video, or a
/// tile with its equipment.
class NoExerciseMotions implements ExerciseMotions {
  const NoExerciseMotions();

  @override
  ExerciseMotion? watch(WidgetRef ref, Exercise exercise) => null;
}
