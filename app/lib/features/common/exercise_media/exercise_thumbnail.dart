import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/exercise_photo_providers.dart';
import '../../../data/media/exercise_media_providers.dart';
import '../../../domain/model/exercise.dart';
import '../exercise_placeholder.dart';
import 'exercise_media_sheet.dart';
import 'exercise_motions.dart';
import 'exercise_photo_image.dart';

/// The picture of an exercise in a list: the lifter's own photo of it,
/// else a moment of its movement, else the still of its YouTube video, or,
/// without any or when that cannot be loaded, a tile with a drawing of its
/// equipment in the colour of its muscle group. It stands still: the
/// movement plays, or the photo is seen whole, behind a tap, in a sheet,
/// when [opensPicture] says so.
class ExerciseThumbnail extends ConsumerWidget {
  const ExerciseThumbnail({
    required this.exercise,
    this.width = 76,
    this.height = 50,
    this.radius = 12,
    this.opensPicture = false,
    super.key,
  });

  final Exercise exercise;
  final double width;
  final double height;
  final double radius;

  /// A tap opens the photo or the movement, where the exercise has one.
  final bool opensPicture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = watchExercisePhoto(ref, exercise);
    final motion = watchExerciseMotion(ref, exercise);
    final still =
        motion?.still() ??
        _VideoStill(exercise: exercise, width: width, height: height);
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: photo == null
            ? still
            : ExercisePhotoImage(
                photo: photo,
                side: math.max(width, height),
                fallback: still,
              ),
      ),
    );
    if (!opensPicture || (photo == null && motion == null)) return picture;
    return GestureDetector(
      key: ValueKey('exercise_thumbnail_play.${exercise.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => showExerciseMediaSheet(
        context,
        exercise: exercise,
        photo: photo,
        motion: motion,
      ),
      child: picture,
    );
  }
}

class _VideoStill extends ConsumerWidget {
  const _VideoStill({
    required this.exercise,
    required this.width,
    required this.height,
  });

  final Exercise exercise;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final still = watchVideoStill(ref, exercise.videoUrl, small: true);
    final placeholder = ExercisePlaceholder(
      muscle: exercise.primaryMuscles.firstOrNull,
      equipment: exercise.equipment.firstOrNull,
      glyphSize: height * 0.54,
    );
    if (still == null) return placeholder;
    return Image.network(
      still,
      fit: BoxFit.cover,
      cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => placeholder,
      frameBuilder: (context, child, frame, wasSync) => AnimatedOpacity(
        opacity: frame == null && !wasSync ? 0 : 1,
        duration: const Duration(milliseconds: 200),
        child: child,
      ),
    );
  }
}
