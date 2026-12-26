import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/model/exercise.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/muscle_progress.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'muscle_progress_sheet.dart';
import 'progress_card.dart';
import 'progress_providers.dart';
import 'progress_text.dart';

/// Which muscles progress and which need attention, each with the reason
/// in plain words; a tap on one opens its exercises.
class MuscleProgressCard extends ConsumerWidget {
  const MuscleProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(muscleProgressProvider);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    List<MuscleProgress> having(Set<MuscleStatus> statuses) => [
      for (final p in all ?? const <MuscleProgress>[])
        if (statuses.contains(p.status)) p,
    ];
    final attention = having({MuscleStatus.declining, MuscleStatus.stagnating});
    final progressing = having({MuscleStatus.progressing});
    final holding = having({MuscleStatus.holding});
    final unknown = having({MuscleStatus.notEnoughData});
    final hasTrends =
        attention.isNotEmpty || progressing.isNotEmpty || holding.isNotEmpty;
    Widget group(String title, List<MuscleProgress> muscles) => _Group(
      title: title,
      children: [
        for (final p in muscles) _MuscleRow(progress: p, exercises: exercises),
      ],
    );
    return ProgressCard(
      key: const Key('muscle_progress_card'),
      title: l10n.pgMuscleTitle,
      caption: windowCaption(l10n, ref.watch(progressRangeProvider)),
      children: [
        if (all == null)
          const SizedBox(height: 40)
        else if (!hasTrends)
          ProgressEmpty(l10n.pgMuscleEmpty),
        if (attention.isNotEmpty) group(l10n.pgMuscleGroupAttention, attention),
        if (progressing.isNotEmpty)
          group(l10n.pgMuscleGroupProgressing, progressing),
        if (holding.isNotEmpty) group(l10n.pgMuscleGroupHolding, holding),
        if (unknown.isNotEmpty)
          _Group(
            title: l10n.pgMuscleGroupNoData,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in unknown)
                    InkWell(
                      key: Key('muscle_progress_${p.muscle}'),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      onTap: () => showMuscleProgressSheet(context, p),
                      child: InfoPill(muscleLabel(l10n, p.muscle)),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.upperIn(context),
          style: AppText.eyebrow.copyWith(color: context.c.mu),
        ),
        const SizedBox(height: 6),
        ...children,
      ],
    ),
  );
}

class _MuscleRow extends ConsumerWidget {
  const _MuscleRow({required this.progress, required this.exercises});

  final MuscleProgress progress;
  final Map<String, Exercise> exercises;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final color = statusColor(c, progress.status);
    final change = progress.change;
    return InkWell(
      key: Key('muscle_progress_${progress.muscle}'),
      onTap: () => showMuscleProgressSheet(context, progress),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    muscleLabel(l10n, progress.muscle),
                    style: AppText.secondary.copyWith(
                      color: c.tx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    muscleReason(l10n, progress, exercises, unit),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            if (change != null) ...[
              const SizedBox(width: 8),
              Text(
                formatChange(l10n, change),
                style: AppText.counter.copyWith(color: color),
              ),
            ],
            Icon(Icons.chevron_right_rounded, size: 18, color: c.li),
          ],
        ),
      ),
    );
  }
}
