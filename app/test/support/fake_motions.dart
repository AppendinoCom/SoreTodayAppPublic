import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/common/exercise_media/exercise_motions.dart';

/// Gives a movement to the exercises whose library id is among [ids], and
/// to no other, whatever this build of the app brings along.
Override withMotions(Set<String> ids) =>
    exerciseMotionsProvider.overrideWithValue(_FakeMotions(ids));

class _FakeMotions implements ExerciseMotions {
  const _FakeMotions(this.ids);

  final Set<String> ids;

  @override
  ExerciseMotion? watch(WidgetRef ref, Exercise exercise) =>
      ids.contains(exercise.libraryId) ? const _FakeMotion() : null;
}

class _FakeMotion implements ExerciseMotion {
  const _FakeMotion();

  @override
  Widget still() => const FakeStill();

  @override
  Widget moving({Key? key}) => FakeMoving(key: key);
}

class FakeStill extends StatelessWidget {
  const FakeStill({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class FakeMoving extends StatelessWidget {
  const FakeMoving({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
