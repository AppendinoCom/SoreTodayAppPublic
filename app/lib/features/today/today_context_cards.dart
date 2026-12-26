import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/onboarding_providers.dart';
import '../../data/routine_providers.dart';
import '../../domain/run/day_status.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'getting_started_card.dart';
import 'today_actions.dart';
import 'today_hero_provider.dart';
import 'import_from_app_row.dart';
import 'workout_entry_cards.dart';

/// At most one card follows the week on Today, the most pressing: a
/// workout left unfinished on an earlier day (one of today is the card at
/// the top), else the offer to bring a history from another app.
class TodayContextCard extends ConsumerWidget {
  const TodayContextCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(todayHeroWorkoutIdProvider);
    final heroDay = switch (ref.watch(todayHeroProvider)) {
      HeroPlanned(:final main) => programDayOf(main),
      _ => null,
    };
    final open = ref.watch(openFreeWorkoutProvider).value;
    final run = ref.watch(runStateProvider).value;
    final next = run?.progress.next;
    final dayWorkout = next == null
        ? null
        : run!.progress.workoutAt(next.weekNumber, next.dayId);
    final dayInProgress =
        dayWorkout != null &&
        dayWorkout.id != shown &&
        heroDay != (week: next!.weekNumber, dayId: next.dayId) &&
        run!.progress.statusOf(next.weekNumber, next.dayId) ==
            DayStatus.inProgress;
    final profile = ref.watch(onboardingProfileProvider).value;
    final listShows = ref.watch(gettingStartedVisibleProvider);
    final offersImport =
        profile != null && profile.historySource == null && !listShows;
    final card = open != null && open.id != shown
        ? OpenWorkoutCard(workout: open, isCompact: true)
        : dayInProgress
        ? _ContinueDayCard(state: run)
        : offersImport
        ? const ImportFromAppRow()
        : null;
    if (card == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(top: 12), child: card);
  }
}

/// The program's day started and not finished, while Today shows another
/// way to train.
class _ContinueDayCard extends ConsumerWidget {
  const _ContinueDayCard({required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = state.progress.next!;
    final plan = state.progress.plan(day.weekNumber, day.dayId);
    return SurfaceCard(
      key: const ValueKey('today_continue_day'),
      onTap: () =>
          openDayWorkout(context, ref, state, day.weekNumber, day.dayId),
      child: Row(
        children: [
          IconTile(Icons.play_arrow_rounded, color: c.am, tint: c.aml),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(l10n.rtWorkoutInProgress),
                const SizedBox(height: 4),
                Text(
                  plan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
        ],
      ),
    );
  }
}
