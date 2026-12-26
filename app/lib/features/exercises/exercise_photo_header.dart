import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_media/exercise_media_sheet.dart';
import '../common/exercise_media/exercise_photo_image.dart';
import '../common/exercise_placeholder.dart';

/// The lifter's own photo of an exercise, large at the top of its page. A
/// tap shows it whole.
class ExercisePhotoHeader extends StatelessWidget {
  const ExercisePhotoHeader({
    required this.exercise,
    required this.photo,
    super.key,
  });

  final Exercise exercise;
  final File photo;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).exPhotoShow,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: context.shadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: context.c.seg),
              ExercisePhotoImage(
                photo: photo,
                side: MediaQuery.sizeOf(context).width,
                fallback: ExercisePlaceholder(
                  muscle: exercise.primaryMuscles.firstOrNull,
                  equipment: exercise.equipment.firstOrNull,
                  glyphSize: 96,
                ),
              ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: const Key('exercise_photo_header'),
                  onTap: () => showExerciseMediaSheet(
                    context,
                    exercise: exercise,
                    photo: photo,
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
