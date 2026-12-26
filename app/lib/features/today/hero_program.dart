import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../program/program.dart';
import 'hero_frame.dart';

/// The program waits: paused ([isPaused]) with the way to resume it, or
/// its cycle finished with the way to the next.
class ProgramStandingHero extends ConsumerWidget {
  const ProgramStandingHero({required this.isPaused, super.key});

  final bool isPaused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(runStateProvider).value;
    if (state == null) return const SizedBox.shrink();
    return isPaused ? _PausedHero(state: state) : _CycleDoneHero(state: state);
  }
}

class _PausedHero extends ConsumerWidget {
  const _PausedHero({required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final upNext = state.progress.next;
    final startsOn = state.run.startsOn;
    final since = formatDay(startsOn ?? state.run.pausedAt!, l10n.localeName);
    return HeroFrame(
      name: 'paused',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                startsOn == null
                    ? Icons.pause_rounded
                    : Icons.event_available_rounded,
                color: c.am,
                tint: c.aml,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      startsOn == null
                          ? l10n.programPaused
                          : l10n.programNotStarted,
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      startsOn == null
                          ? l10n.pausedSince(since)
                          : l10n.programStartsOn(since),
                      style: AppText.secondary.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            upNext == null
                ? l10n.pausedBodyDone(planUnitOf(state.run.program))
                : state.run.program.weeks.isEmpty
                ? l10n.rtPausedBodyPlain(
                    state.progress.plan(upNext.weekNumber, upNext.dayId).name,
                  )
                : l10n.pausedBody(
                    planUnitOf(state.run.program),
                    state.progress.plan(upNext.weekNumber, upNext.dayId).name,
                    upNext.weekNumber,
                  ),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 16),
          HeroPrimaryButton(
            key: const ValueKey('today_resume'),
            label: startsOn == null ? l10n.resumeProgram : l10n.startProgramNow,
            plays: false,
            onPressed: () => ref.read(runControllerProvider).resume(state),
          ),
          if (upNext != null)
            Center(
              child: TextButton(
                onPressed: () => context.push(
                  programDayRoute(upNext.weekNumber, upNext.dayId),
                ),
                child: Text(l10n.viewPlan),
              ),
            ),
        ],
      ),
    );
  }
}

class _CycleDoneHero extends ConsumerWidget {
  const _CycleDoneHero({required this.state});

  final RunState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final progress = state.progress;
    final unit = planUnitOf(state.run.program);
    return HeroFrame(
      name: 'cycle_done',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events_rounded, color: c.gr, size: 20),
              const SizedBox(width: 8),
              Eyebrow(l10n.cycleLabel(unit, state.run.cycle), color: c.gr),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.cycleDoneTitle(unit),
            style: AppText.detailTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.cycleDoneSummary(
              unit,
              progress.completedCount,
              progress.trainingDays.length,
            ),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 18),
          HeroPrimaryButton(
            key: const ValueKey('today_next_cycle'),
            label: l10n.startCycle(unit, state.run.cycle + 1),
            plays: false,
            onPressed: () => confirmNextCycle(context, ref, state),
          ),
          Center(
            child: TextButton(
              onPressed: () => context.go(programRoute),
              style: TextButton.styleFrom(foregroundColor: c.gr),
              child: Text(l10n.lookBack(unit)),
            ),
          ),
        ],
      ),
    );
  }
}
