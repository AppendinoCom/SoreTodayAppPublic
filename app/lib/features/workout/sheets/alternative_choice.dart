import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/model/exercise.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/exercise_media/exercise_thumbnail.dart';
import '../../common/stats/muscle_labels.dart';
import '../workout_widgets.dart';

/// Says that the planned exercise cannot be done in the gym, and why.
class MissingBanner extends StatelessWidget {
  const MissingBanner(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const Key('alternatives_missing'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, size: 18, color: c.am),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.secondary.copyWith(
                fontWeight: FontWeight.w500,
                color: c.tx,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One exercise to choose, with its video beside it.
class AlternativeChoice extends StatelessWidget {
  const AlternativeChoice({
    required this.exercise,
    required this.isPicked,
    required this.onTap,
    this.tag,
    this.warning,
    super.key,
  });

  final Exercise exercise;
  final String? tag;

  /// What keeps the exercise from being done in the gym, if anything.
  final String? warning;
  final bool isPicked;

  /// `null` for the exercise being done: there is nothing to choose.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final about = [
      for (final muscle in exercise.primaryMuscles) muscleLabel(l10n, muscle),
      for (final id in exercise.equipment) equipmentLabel(l10n, id),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isPicked ? c.acl : c.inputBg,
        borderRadius: BorderRadius.circular(AppRadii.option),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.option),
              border: Border.all(
                color: isPicked ? c.ac : c.bd,
                width: isPicked ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                ExerciseThumbnail(
                  exercise: exercise,
                  width: 72,
                  height: 48,
                  radius: 10,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: AppText.cardTitleSm.copyWith(
                          color: onTap == null ? c.mu : c.tx,
                        ),
                      ),
                      if (about.isNotEmpty)
                        Text(
                          about,
                          style: AppText.caption.copyWith(color: c.mu),
                        ),
                      if (warning != null && onTap != null)
                        Text(
                          warning!,
                          style: AppText.caption.copyWith(color: c.am),
                        ),
                    ],
                  ),
                ),
                if (tag != null) ...[
                  const SizedBox(width: 8),
                  TagBadge(tag!, color: onTap == null ? c.mu : c.ac),
                ],
                if (isPicked) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_circle_rounded, color: c.ac, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
