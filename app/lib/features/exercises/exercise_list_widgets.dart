import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import '../common/exercise_media/exercise_thumbnail.dart';

/// What a list says under an exercise's name: its muscle group and the
/// equipment it is known by.
String exerciseSubtitle(AppLocalizations l10n, Exercise exercise) => [
  ...exercise.primaryMuscles.take(2).map((muscle) => muscleLabel(l10n, muscle)),
  if (exercise.equipment.firstOrNull case final equipment?)
    equipmentLabel(l10n, equipment),
].join(' · ');

/// One exercise of the list: its picture, name, muscle group, equipment
/// and when it was last trained.
class ExerciseListRow extends StatelessWidget {
  const ExerciseListRow({
    required this.exercise,
    required this.onTap,
    required this.now,
    this.lastTrained,
    super.key,
  });

  final Exercise exercise;
  final VoidCallback onTap;
  final DateTime now;
  final DateTime? lastTrained;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final about = exerciseSubtitle(l10n, exercise);
    final last = lastTrained;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: StatsCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
        child: Row(
          children: [
            ExerciseThumbnail(exercise: exercise),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  if (about.isNotEmpty || last != null) ...[
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: about),
                          if (about.isNotEmpty && last != null)
                            const TextSpan(text: ' · '),
                          if (last != null)
                            TextSpan(
                              text: relativeDay(l10n, last, now),
                              style: TextStyle(color: c.acd),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ],
              ),
            ),
            if (exercise.isCustom)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: InfoPill(l10n.exOwn, color: c.pu, tint: c.pul),
              ),
            Icon(Icons.chevron_right_rounded, color: c.li, size: 20),
          ],
        ),
      ),
    );
  }
}

/// The heading of a section: a letter or a muscle group.
class ExerciseSectionTitle extends StatelessWidget {
  const ExerciseSectionTitle(this.title, {this.count, super.key});

  final String title;

  /// How many exercises the section holds; left out, none is shown.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
      child: Row(
        children: [
          Text(
            title.upperIn(context),
            style: AppText.eyebrow.copyWith(color: c.acd, fontSize: 12),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Text('$count', style: AppText.caption.copyWith(color: c.li)),
          ],
        ],
      ),
    );
  }
}

/// The search box above the list.
class ExerciseSearchField extends StatelessWidget {
  const ExerciseSearchField({
    required this.controller,
    required this.onChanged,
    this.fieldKey,
    this.hint,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// What the empty field says; that it searches exercises when left out.
  final String? hint;

  /// The key of the text field itself, for whoever types into it.
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.option),
      borderSide: BorderSide(color: c.bds),
    );
    return TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppText.bodyLg.copyWith(color: c.tx),
      decoration: InputDecoration(
        hintText: hint ?? l10n.exSearchHint,
        isDense: true,
        fillColor: c.card,
        enabledBorder: border,
        border: border,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        prefixIcon: Icon(Icons.search_rounded, color: c.mu, size: 20),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: Icon(Icons.close_rounded, color: c.mu, size: 18),
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
    );
  }
}

/// Says how many exercises the gym filter keeps away and offers to show
/// them; nothing when it keeps none away.
class GymHiddenNote extends StatelessWidget {
  const GymHiddenNote({
    required this.hidden,
    required this.gymName,
    required this.onShowAll,
    super.key,
  });

  final int hidden;
  final String gymName;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    if (hidden <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          Text(
            l10n.gymFilterHidden(hidden, gymName),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          TextButton(
            key: const Key('exercise_filter_show_all'),
            onPressed: onShowAll,
            child: Text(l10n.gymFilterShowAll),
          ),
        ],
      ),
    );
  }
}
