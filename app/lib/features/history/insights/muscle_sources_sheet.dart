import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/stats/muscle_volume.dart';
import '../../../domain/stats/volume_period.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/formatting.dart';
import '../../common/stats/muscle_labels.dart';
import '../../common/stats/stats_widgets.dart';
import 'insight_providers.dart';
import 'volume_widgets.dart';

/// What fed [muscle] in [period]: the exercises and the workouts, each
/// workout opening on a tap.
Future<void> showMuscleSources(
  BuildContext context, {
  required String muscle,
  required VolumePeriod period,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => _SourcesSheet(muscle: muscle, period: period),
);

class _SourcesSheet extends ConsumerWidget {
  const _SourcesSheet({required this.muscle, required this.period});

  final String muscle;
  final VolumePeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sources = ref.watch(muscleSourcesProvider((muscle, period)));
    final total = sources.fold(0.0, (sum, s) => sum + s.sets);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Padding(
          key: const Key('muscle_sources'),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                muscleLabel(l10n, muscle),
                style: AppText.detailTitle.copyWith(color: c.tx),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.volSourcesTotal(formatSets(total, l10n.localeName)),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
              const SizedBox(height: 8),
              if (sources.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.volSourcesNone,
                    textAlign: TextAlign.center,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                )
              else
                Flexible(
                  child: SingleChildScrollView(
                    child: _SourcesList(sources: sources),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourcesList extends ConsumerWidget {
  const _SourcesList({required this.sources});

  final List<MuscleSource> sources;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final entries = ref.watch(historyEntryByIdProvider);
    final byExercise = <String, double>{};
    final byWorkout = <String, double>{};
    final startOf = <String, DateTime>{};
    for (final source in sources) {
      final entry = source.entry;
      byExercise[entry.exerciseId] =
          (byExercise[entry.exerciseId] ?? 0) + source.sets;
      byWorkout[entry.workoutId] =
          (byWorkout[entry.workoutId] ?? 0) + source.sets;
      startOf[entry.workoutId] = entry.startedAt;
    }
    final ranked = byExercise.keys.toList()
      ..sort((a, b) => byExercise[b]!.compareTo(byExercise[a]!));
    String sets(double value) =>
        l10n.volSets(formatSets(value, l10n.localeName));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.volSourcesExercises),
        for (final id in ranked)
          _SourceRow(
            title: exercises[id]?.name ?? id,
            value: sets(byExercise[id]!),
          ),
        SectionHeader(l10n.volSourcesWorkouts),
        for (final MapEntry(key: id, value: value) in byWorkout.entries)
          _SourceRow(
            key: Key('muscle_source_$id'),
            title: l10n.routineName(entries[id]?.dayName ?? l10n.rtFreeWorkout),
            subtitle: formatDay(startOf[id]!, l10n.localeName),
            value: sets(value),
            onTap: () => context.push(historyWorkoutRoute(id)),
          ),
      ],
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(value, style: AppText.counter.copyWith(color: c.tx)),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
            ],
          ],
        ),
      ),
    );
  }
}
