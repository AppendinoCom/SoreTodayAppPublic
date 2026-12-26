import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/body_weight_providers.dart';
import '../../../data/health/health_body_importer.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/cardio_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/body_weight/body_weight.dart';
import '../../../domain/cardio/cardio_stats.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/stats/muscle_progress.dart';
import '../../../domain/stats/progress_layout.dart';
import '../../../domain/stats/training_sets.dart';
import '../../../domain/stats/weekly_stats.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../body_weight/body_weight.dart';
import '../../body_weight/health_body_widgets.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../../common/stats/muscle_labels.dart';
import '../../program/run_widgets.dart';
import '../progress_providers.dart';
import '../progress_text.dart';
import 'mini_charts.dart';
import 'summary_text.dart';

/// The overview card of [group]: one headline number, a small chart and
/// at most one line of caution; a tap opens the group's page.
class ProgressGroupCard extends StatelessWidget {
  const ProgressGroupCard({
    required this.group,
    required this.workouts,
    super.key,
  });

  final ProgressGroup group;
  final List<Workout> workouts;

  @override
  Widget build(BuildContext context) => switch (group) {
    ProgressGroup.strength => _StrengthCard(workouts: workouts),
    ProgressGroup.body => const _BodyCard(),
    ProgressGroup.cardio => const _CardioCard(),
  };
}

/// The route of [group]'s page.
String progressGroupRoute(ProgressGroup group) =>
    '$progressRoute/${group.name}';

class _StrengthCard extends ConsumerWidget {
  const _StrengthCard({required this.workouts});

  final List<Workout> workouts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final muscles = ref.watch(summaryMusclesProvider) ?? const [];
    final counts = muscleCounts(muscles);
    MuscleProgress? most(MuscleStatus status, bool highest) {
      final found = [
        for (final m in muscles)
          if (m.status == status && m.change != null) m,
      ]..sort((a, b) => a.change!.compareTo(b.change!));
      return highest ? found.lastOrNull : found.firstOrNull;
    }

    final best = most(MuscleStatus.progressing, true);
    final worst = most(MuscleStatus.declining, false);
    final sets = weeklyTotals(
      workouts,
      now: ref.watch(clockProvider)(),
      weeks: 8,
      measure: (w) =>
          workSetCount(w.exercises.expand((e) => e.sets)).toDouble(),
    );
    return _GroupCard(
      group: ProgressGroup.strength,
      icon: Icons.fitness_center_rounded,
      color: c.ac,
      tint: c.acl,
      title: l10n.pvStrength,
      headline: counts.assessed == 0
          ? l10n.pvNotEnough
          : l10n.pvMusclesUp(counts.up, counts.assessed),
      sub: best == null
          ? l10n.pvStrengthWindow
          : l10n.pvBestGain(
              muscleLabel(l10n, best.muscle),
              formatChange(l10n, best.change!),
            ),
      caution: worst == null
          ? null
          : l10n.pvMuscleWentDown(
              muscleLabel(l10n, worst.muscle),
              formatChange(l10n, worst.change!),
            ),
      // The week in progress is left out: half a week of sets would read
      // as a drop next to a headline that says the muscles went up.
      chart: Sparkline(
        values: [for (final w in sets.take(sets.length - 1)) w.value],
        color: c.ac,
      ),
    );
  }
}

class _BodyCard extends ConsumerWidget {
  const _BodyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final from = today.addDays(-56);
    final weighIns = sortedByDay(
      ref.watch(weighInsProvider).value ?? const <WeighIn>[],
    );
    final latest = weighIns.lastOrNull;
    final rate = ref.watch(weightRateProvider);
    final reading = ref.watch(healthBodyReadingProvider).value;
    final store = healthStoreName(l10n);
    return _GroupCard(
      group: ProgressGroup.body,
      icon: Icons.monitor_weight_outlined,
      color: c.pu,
      tint: c.pul,
      title: l10n.pvBody,
      headline: latest == null
          ? l10n.pvNoWeighIns
          : bodyWeightLabel(l10n, unit, latest.kilograms),
      sub: latest == null
          ? switch (reading) {
              HealthBodyReading.off => l10n.hbUseSub(store),
              HealthBodyReading.on => l10n.hbNothingSub(store),
              _ => l10n.pvNoWeighInsSub,
            }
          : rate == null
          ? l10n.pvRateUnknown
          : l10n.pvRateAWeek(
              weightChangeLabel(l10n, unit, rate.kilogramsPerWeek),
            ),
      chart: latest == null
          ? _EmptyBodyActions(offerHealth: offersHealth(reading))
          : Sparkline(
              values: [
                for (final w in weighIns)
                  if (w.day.compareTo(from) >= 0) w.kilograms,
              ],
              color: c.pu,
            ),
    );
  }
}

/// No weigh-in yet: read the weight from the health store first when it
/// can be, log it by hand second.
class _EmptyBodyActions extends ConsumerWidget {
  const _EmptyBodyActions({required this.offerHealth});

  final bool offerHealth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final log = offerHealth
        ? TextButton(
            key: const Key('progress_log_weight'),
            style: TextButton.styleFrom(minimumSize: const Size(0, 36)),
            onPressed: () => context.push(bodyWeightRoute),
            child: Text(l10n.pvLogWeight),
          )
        : FilledButton.tonal(
            key: const Key('progress_log_weight'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => context.push(bodyWeightRoute),
            child: Text(l10n.pvLogWeight),
          );
    if (!offerHealth) return log;
    // The card's row gives no width; the store's name alone keeps it
    // short ("Health Connect" is long).
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FilledButton.tonalIcon(
            key: const Key('progress_use_health'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: () => connectHealthBody(context, ref),
            icon: const Icon(Icons.favorite_border_rounded, size: 18),
            label: Text(
              healthStoreName(l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          log,
        ],
      ),
    );
  }
}

class _CardioCard extends ConsumerWidget {
  const _CardioCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weeks = cardioWeeks(
      ref.watch(cardioActivitiesProvider),
      now: ref.watch(clockProvider)(),
    );
    final minutes = (weeks.last.seconds / 60).round();
    return _GroupCard(
      group: ProgressGroup.cardio,
      icon: Icons.directions_run_rounded,
      color: c.bl,
      tint: c.bll,
      title: l10n.pvCardio,
      headline: minutes == 0
          ? l10n.pvCardioNone
          : l10n.pvCardioMinutes(minutes),
      sub: l10n.pvCardioSub,
      chart: MiniBars(
        values: [for (final w in weeks) w.seconds / 60],
        color: c.bl,
        width: 96,
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.headline,
    required this.sub,
    required this.chart,
    this.caution,
  });

  final ProgressGroup group;
  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String headline;
  final String sub;
  final Widget chart;
  final String? caution;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final warning = caution;
    return SurfaceCard(
      key: Key('progress_group_${group.name}'),
      onTap: () => context.push(progressGroupRoute(group)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon, color: color, tint: tint),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: AppText.detailTitle.copyWith(
                        color: c.tx,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(sub, style: AppText.caption.copyWith(color: c.mu)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              chart,
            ],
          ),
          if (warning != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.am,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    warning,
                    style: AppText.secondary.copyWith(color: c.am),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
