import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/muscle_volume.dart';
import '../../domain/stats/strength_trend.dart';
import '../../domain/stats/volume_period.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_format.dart';
import '../history/insights/insight_providers.dart';
import '../history/insights/volume_widgets.dart';
import 'muscle_progress_sheet.dart';
import 'progress_card.dart';
import 'progress_providers.dart';
import 'progress_text.dart';

/// The lifts the lifter does most: estimated max then and now.
class KeyLiftsCard extends ConsumerWidget {
  const KeyLiftsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lifts = ref.watch(keyLiftsProvider);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final locale = l10n.localeName;
    return ProgressCard(
      key: const Key('key_lifts_card'),
      title: l10n.pgLiftsTitle,
      caption: ref.watch(progressRangeProvider) == ProgressRange.fourWeeks
          ? l10n.pgLiftsSub
          : l10n.pvLiftsSubRange(
              windowCaption(l10n, ref.watch(progressRangeProvider)),
            ),
      children: [
        if (lifts != null && lifts.isEmpty) ProgressEmpty(l10n.pgLiftsEmpty),
        const SizedBox(height: 4),
        for (final lift in lifts ?? const <ExerciseTrend>[])
          LiftRow(
            lift: lift,
            name: exercises[lift.exerciseId]?.name ?? lift.exerciseId,
            line:
                '${formatEstimate(lift.earlier.estimate, unit, locale)} → '
                '${formatEstimate(lift.recent.estimate, unit, locale)}',
          ),
      ],
    );
  }
}

/// Whether strength held across the key lifts: what matters while
/// losing fat.
class StrengthKeptCard extends ConsumerWidget {
  const StrengthKeptCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final lifts = ref.watch(keyLiftsProvider) ?? const [];
    final kept = strengthKept(lifts);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    return ProgressCard(
      key: const Key('strength_kept_card'),
      title: l10n.pgKeptTitle,
      caption: windowCaption(l10n, ref.watch(progressRangeProvider)),
      children: kept == null
          ? [ProgressEmpty(l10n.pgKeptEmpty)]
          : [
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    kept ? Icons.check_circle_rounded : Icons.trending_down,
                    size: 20,
                    color: kept ? c.gr : c.am,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (kept ? l10n.pgKeptYes : l10n.pgKeptNo)(
                        formatChange(
                          l10n,
                          medianOf([for (final l in lifts) l.change]),
                        ),
                      ),
                      style: AppText.secondary.copyWith(
                        color: c.tx,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final lift in lifts)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '${liftLine(l10n, lift, exercises, unit)}  '
                    '${formatChange(l10n, lift.change)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
            ],
    );
  }
}

/// Sets a week per muscle over the last four weeks against the range many
/// lifters aim for; a tap opens the muscle volume.
class VolumeRangeCard extends ConsumerWidget {
  const VolumeRangeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = volumePeriodOf(
      VolumeRange.fourWeeks,
      now: ref.watch(clockProvider)(),
      firstWeekday: firstWeekdayOf(context),
    );
    final volume = ref.watch(muscleVolumeProvider(period));
    final before = ref.watch(muscleVolumeProvider(period.before));
    final muscles = [
      for (final muscle in volume?.ranked ?? const <String>[])
        if (usualWeeklySets(muscle) != null) muscle,
    ];
    final top = muscles.isEmpty ? 0.0 : volume!.perWeek(muscles.first);
    final scale = (top > fullColourSets + 4 ? top : fullColourSets + 4) * 1.05;
    return ProgressCard(
      key: const Key('volume_range_card'),
      title: l10n.pgVolumeTitle,
      caption: l10n.pgVolumeSub,
      onTap: () => context.push(muscleVolumeRoute),
      children: [
        if (volume != null && muscles.isEmpty)
          ProgressEmpty(l10n.pgVolumeEmpty),
        const SizedBox(height: 6),
        for (final muscle in muscles)
          VolumeRow(
            muscle: muscle,
            perWeek: volume!.perWeek(muscle),
            before: before?.perWeek(muscle) ?? 0,
            scale: scale,
            isSelected: false,
            onTap: () => context.push(muscleVolumeRoute),
          ),
      ],
    );
  }
}
