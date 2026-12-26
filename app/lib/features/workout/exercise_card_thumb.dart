import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../domain/workout_sheet.dart';
import '../common/exercise_placeholder.dart';
import '../common/exercise_media/exercise_thumbnail.dart';

/// The picture at the head of an exercise card, with a small chip on its
/// corner: the exercise's number, or what became of it (done, skipped).
///
/// The one place the card draws an exercise's picture, so it can be
/// swapped for another thumbnail without touching the card.
class ExerciseCardThumb extends StatelessWidget {
  const ExerciseCardThumb({
    required this.exercise,
    required this.sheet,
    required this.number,
    required this.isOpen,
    super.key,
  });

  static const size = 40.0;

  /// `null` for an exercise the app does not know (any more).
  final Exercise? exercise;
  final ExerciseSheet sheet;
  final int number;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final exercise = this.exercise;
    return SizedBox.square(
      dimension: size + 4,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: exercise == null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const SizedBox.square(
                      dimension: size,
                      child: ExercisePlaceholder(glyphSize: size * 0.54),
                    ),
                  )
                : ExerciseThumbnail(
                    key: ValueKey('workout_thumb.${exercise.id}'),
                    exercise: exercise,
                    width: size,
                    height: size,
                    radius: 10,
                  ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _StateChip(sheet: sheet, number: number, isOpen: isOpen),
          ),
        ],
      ),
    );
  }
}

/// The exercise's number, or what became of it: done, skipped, in work.
class _StateChip extends StatelessWidget {
  const _StateChip({
    required this.sheet,
    required this.number,
    required this.isOpen,
  });

  final ExerciseSheet sheet;
  final int number;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (
      Color fill,
      Color ink,
      IconData? icon,
    ) = sheet.isComplete || sheet.isEndedEarly
        ? (c.gr, c.onAccent, Icons.check_rounded)
        : sheet.isSkipped
        ? (c.aml, c.am, Icons.skip_next_rounded)
        : isOpen
        ? (c.ac, c.onAccent, null)
        : sheet.doneCount > 0
        ? (c.acl, c.acd, null)
        : (c.seg, c.mu, null);
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.card, width: 1.5),
      ),
      child: icon != null
          ? Icon(icon, size: 11, color: ink)
          : Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: AppText.tab.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
    );
  }
}
