import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/model/routine.dart';
import '../../domain/plan/day_estimate.dart';
import '../../domain/today/today_hero_state.dart';
import '../../domain/today/today_outlook.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../domain/wellness/plan_as_applied.dart';
import '../../domain/wellness/workout_readiness.dart';
import '../../domain/run/day_status.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';
import '../wellness/wellness.dart';
import 'hero_frame.dart';
import 'planned_routine.dart';
import 'proposal_notice.dart';
import 'today_actions.dart';
import 'today_day_parts.dart';
import 'today_text.dart';

/// Today has a plan: where it comes from, what it is, its first
/// exercises and Start; a proposal about it comes first.
class PlannedHero extends ConsumerWidget {
  const PlannedHero({required this.state, super.key});

  final HeroPlanned state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final compact = isCompactHero(context);
    final main = state.main;
    final day = _PlannedDay.of(ref, l10n, main, compact: compact);
    final muted = AppText.secondary.copyWith(color: c.mu);
    return HeroFrame(
      name: state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.proposalPending) ...[
            const ProposalNotice(),
            const SizedBox(height: 16),
          ] else
            const _ReadinessOffer(),
          Row(
            children: [
              Expanded(child: Eyebrow(day.eyebrow, color: c.acd)),
              const AnsweredTodayChip(),
            ],
          ),
          const SizedBox(height: 6),
          _Title(name: day.title, onTap: day.open),
          const SizedBox(height: 6),
          Row(
            children: [
              if (!compact) ...[
                Icon(Icons.schedule_rounded, size: 18, color: c.mu),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  [
                    day.meta,
                    if (main.cardioAfter case final m?) l10n.wpPlusCardio(m),
                  ].where((part) => part.isNotEmpty).join(' · '),
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ),
            ],
          ),
          if (!compact)
            for (final u in state.missedYesterday)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.tsMissedYesterday(upcomingTitle(l10n, u)),
                  key: const ValueKey('today_missed_yesterday'),
                  style: AppText.bodySm.copyWith(color: c.am),
                ),
              ),
          if (!compact)
            for (final u in state.alsoToday)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.thAlsoToday(upcomingName(l10n, u)),
                  key: const ValueKey('today_also_today'),
                  style: muted,
                ),
              ),
          if (!compact && !state.proposalPending && day.preview != null) ...[
            const SizedBox(height: 12),
            day.preview!,
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: HeroPrimaryButton(
                  key: const ValueKey('today_start_day'),
                  label: day.isBegun
                      ? l10n.continueWorkout
                      : compact
                      ? l10n.thStart
                      : l10n.startWorkout,
                  onPressed: () => startUpcoming(context, ref, main),
                ),
              ),
              if (day.skip case final skip?) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('today_skip_day'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.tx,
                    side: BorderSide(color: c.bd),
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  onPressed: skip,
                  child: Text(l10n.skipButton),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The day's Readiness offer, with room under it when shown.
class _ReadinessOffer extends StatelessWidget {
  const _ReadinessOffer();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 16),
    child: ReadinessOfferNotice(),
  );
}

/// The day's name, a tap from its whole plan when it has one.
class _Title extends StatelessWidget {
  const _Title({required this.name, this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      name,
      style: AppText.detailTitle.copyWith(color: context.c.tx),
    );
    if (onTap == null) return text;
    return InkWell(
      key: const ValueKey('today_view_plan'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.option),
      child: Align(alignment: AlignmentDirectional.centerStart, child: text),
    );
  }
}

/// What the hero says about the session planned: the program's day, a
/// routine of the week or an item of the week plan, eased as today's
/// answer will start it.
class _PlannedDay {
  const _PlannedDay({
    required this.eyebrow,
    required this.title,
    required this.meta,
    this.preview,
    this.open,
    this.skip,
    this.isBegun = false,
  });

  factory _PlannedDay.of(
    WidgetRef ref,
    AppLocalizations l10n,
    Upcoming main, {
    required bool compact,
  }) {
    final context = ref.context;
    final startedToday = ref.watch(planStartedTodayProvider);
    if (plannedRunDayOf(ref, main) case (
      :final run,
      :final week,
      :final dayId,
    )) {
      final status = run.progress.statusOf(week, dayId);
      final isBegun = status == DayStatus.inProgress;
      final planned = run.progress.plan(week, dayId);
      final plan = isBegun ? planned : startedToday(planned);
      final position = run.run.position(week, dayId);
      return _PlannedDay(
        eyebrow: _spotText(l10n, run, main, week, compact: compact),
        title: plan.name,
        meta: _meta(l10n, plan, compact: compact),
        preview: DayExerciseList(plan: plan, exercises: run.exercises),
        isBegun: isBegun,
        open: () => context.push(programDayRoute(week, dayId)),
        skip: status == DayStatus.upNext
            ? () => showSkipSheet(context, ref, run, position)
            : null,
      );
    }
    final routine = weekRoutineOf(ref, main);
    if (routine != null) {
      final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
      final plan = startedToday(routine);
      return _PlannedDay(
        eyebrow: l10n.thPlannedEyebrow,
        title: plan.name,
        meta: _meta(l10n, plan, compact: compact),
        preview: DayExerciseList(plan: plan, exercises: exercises),
      );
    }
    final planned = main.planned;
    return _PlannedDay(
      eyebrow: l10n.thPlannedEyebrow,
      title: upcomingName(l10n, main),
      meta: planned == null ? '' : _plannedMeta(ref, l10n, planned),
    );
  }

  final String eyebrow;
  final String title;
  final String meta;
  final Widget? preview;
  final VoidCallback? open;

  /// Skips the day: only for the program day up next, not begun.
  final VoidCallback? skip;

  /// The program's day was begun on an earlier visit: Start continues it.
  final bool isBegun;
}

/// The week plan's item in a line; cardio on a day answered *Go lighter*
/// with its eased minutes (READINESS_PLAN.md §11.5, board x8).
String _plannedMeta(
  WidgetRef ref,
  AppLocalizations l10n,
  PlannedSession planned,
) {
  final lighter =
      ref.watch(todayReadinessEaseProvider) == ReadinessEase.lighter;
  final eased = lighter && planned.activity == null
      ? easedCardioMinutes(planned.cardio, planned.minutes ?? 0)
      : null;
  return eased == null ? plannedLine(l10n, planned) : l10n.wpMinutes(eased);
}

/// "Min-Max 4x · Week 3 · Day 2"; at large text "Week 3 · Day 2".
String _spotText(
  AppLocalizations l10n,
  RunState run,
  Upcoming main,
  int week, {
  required bool compact,
}) {
  final program = run.run.program;
  final day = main.spot?.dayNumber;
  if (day == null) return l10n.plan(program.name);
  final hasWeeks = program.weeks.isNotEmpty;
  final unit = planUnitOf(program);
  if (compact) {
    return hasWeeks ? l10n.thWeekDay(unit, week, day) : l10n.dayNumber(day);
  }
  return hasWeeks
      ? l10n.thProgramSpot(unit, l10n.plan(program.name), week, day)
      : l10n.thProgramDay(l10n.plan(program.name), day);
}

/// "6 exercises · 16 sets · about 50 min"; at large text without sets.
String _meta(AppLocalizations l10n, Routine plan, {required bool compact}) => [
  l10n.exerciseCount(plan.slots.length),
  if (countWorkSets(plan) case final sets when !compact && sets > 0)
    l10n.setCount(sets),
  l10n.thAboutMinutes(estimateDayMinutes(plan)),
].join(' · ');
