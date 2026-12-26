import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/health/health_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio.dart' show showCardioLogSheet;
import '../common/proposal_day.dart' show healthStoreName;
import '../common/stats/stats_widgets.dart';
import '../shell/workout_in_progress_bar.dart';
import '../wellness/wellness.dart';
import '../workout/workout_controller.dart';
import 'day_summary_provider.dart';
import 'day_summary_view.dart';
import 'hero_in_progress.dart';

/// Activity today (docs/APP_FOCUS.md 3.2, 4): steps and active energy
/// from the health store, today's sessions (imported or logged) with the
/// Strain so far, and *Log an activity* for one done without the app: the
/// cardio log sheet, never live tracking (decision 5).
class ActivityDayCard extends ConsumerWidget {
  const ActivityDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final activity = ref.watch(dayActivityProvider);
    final summary = ref.watch(todaySummaryProvider);
    final connected = ref.watch(healthEnabledProvider).value ?? false;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    return StatsCard(
      key: const Key('wellness_activity'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.wtActivity,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              if (!summary.isEmpty && activity.strain > 0)
                Text(
                  l10n.wtStrainSoFar(activity.strain),
                  key: const Key('wellness_activity_strain'),
                  style: AppText.secondary.copyWith(color: c.ex),
                )
              else if (connected)
                Text(
                  healthStoreName(l10n),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
            ],
          ),
          if (connected) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Tile(
                    label: l10n.wtSteps,
                    value: number.format(activity.steps ?? 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Tile(
                    label: l10n.wtActiveEnergy,
                    value: number.format((activity.activeEnergy ?? 0).round()),
                    unit: l10n.wtKcal,
                  ),
                ),
              ],
            ),
          ],
          if (!summary.isEmpty) DaySummaryList(summary: summary),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('wellness_log_activity'),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => showCardioLogSheet(context, liveElsewhere: true),
              child: Text(l10n.wtLogActivity),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, this.unit});

  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final unit = this.unit;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.caption.copyWith(color: c.mu)),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value),
                  if (unit != null)
                    TextSpan(
                      text: ' $unit',
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                ],
              ),
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
          ],
        ),
      ),
    );
  }
}

/// A workout left open while the app is in Wellness focus (it came by
/// sync, or was started before on this device): the workout screens are
/// hidden, so it is ended from here (docs/APP_FOCUS.md part 6, the reason
/// of P5). Ending it saves it as any finished workout.
class OpenWorkoutCard extends ConsumerWidget {
  const OpenWorkoutCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(workoutInProgressIdProvider).value;
    if (id == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = ref.watch(workoutProvider(id)).value;
    final name =
        view?.name ?? (view?.isFree ?? true ? l10n.rtFreeWorkout : null) ?? '';
    return StatsCard(
      key: const Key('wellness_open_workout'),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DayBadge(icon: Icons.play_arrow_rounded, color: c.am, tint: c.aml),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wtOpenTitle,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.wtOpenBody(name),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('wellness_open_workout_end'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => endWorkoutInProgress(context, ref, id),
                  child: Text(l10n.thEndWorkout),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
