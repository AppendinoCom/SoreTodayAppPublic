import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../common/exercise_media/exercise_motion.dart';

/// The movement of an exercise, large at the top of its page.
class ExerciseMoveHeader extends StatelessWidget {
  const ExerciseMoveHeader({required this.motion, super.key});

  final ExerciseMotion motion;

  /// The pictures are square; a little wider keeps the page compact.
  static const double height = 240;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.card),
      boxShadow: context.shadows.card,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: SizedBox(height: height, child: motion.moving()),
    ),
  );
}
