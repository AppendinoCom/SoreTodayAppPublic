import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/providers.dart';
import '../../data/week_plan_providers.dart';
import '../../data/workout_providers.dart';
import '../../domain/model/planned_set.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/lighter_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../domain/week_planner/program_proposals.dart';
import '../../domain/week_planner/program_week.dart';
import '../program/program.dart';
import 'planner_providers.dart';

/// The lifter's own activities from today on, up to [upcomingPlanDays]
/// ahead: this week's and the coming ones', each once.
final plannedActivitiesProvider = Provider<List<PlannedSession>>((ref) {
  final week = ref.watch(storedWeekProvider).value ?? const <PlannedSession>[];
  final later =
      ref.watch(upcomingPlansProvider).value ?? const <PlannedSession>[];
  final seen = <String>{};
  return [
    for (final s in [...week, ...later])
      if (s.activity != null && seen.add(s.id)) s,
  ];
});

/// The program's days of this week as the proposals see them; empty
/// without a running program with a schedule.
final programSlotsProvider = Provider<List<ProgramSlot>>((ref) {
  final run = ref.watch(runStateProvider).value;
  final week = ref.watch(weekStateProvider).value;
  if (run == null || run.run.isPaused) return const [];
  final today = CalendarDay.of(ref.watch(clockProvider)());
  return programSlots(
    run.progress,
    week?.moves ?? const [],
    today,
    run.exercises,
  );
});

/// The proposals about the program's days not answered yet, the earliest
/// day first (`proposalsFor`). Only the first is offered at a time.
final programProposalsProvider = Provider<List<ProgramProposal>>((ref) {
  final slots = ref.watch(programSlotsProvider);
  if (slots.isEmpty) return const [];
  return proposalsFor(
    today: CalendarDay.of(ref.watch(clockProvider)()),
    slots: slots,
    activities: ref.watch(plannedActivitiesProvider),
  );
});

/// The proposal to offer on [day] (Today, a day of the week planner):
/// the one about that day; `null` when there is none.
final proposalOnProvider = Provider.family<ProgramProposal?, CalendarDay>((
  ref,
  day,
) {
  for (final p in ref.watch(programProposalsProvider)) {
    if (p.slot.day == day || p.swapWith == day) return p;
  }
  return null;
});

final proposalActionsProvider = Provider((ref) => ProposalActions(ref));

/// What the lifter can do with a proposal: take it (with a way back) or
/// decline it for good.
class ProposalActions {
  ProposalActions(this._ref);

  final Ref _ref;

  /// Takes [proposal] and gives back how to undo it. A swap moves the
  /// program day for this week with the day moves (`DayMove`), and in an
  /// accepted planner week trades the two days' items too; the program's
  /// own schedule stays. A milder day or a taper is kept as the answer
  /// and applies when the day's workout is started
  /// ([lighterDayApplierProvider]).
  Future<Future<void> Function()> accept(ProgramProposal proposal) async {
    if (proposal.kind != ProposalKind.swap) {
      await _answer(proposal, ProposalAnswer.lighter);
      return () => _answer(proposal, null);
    }
    final to = proposal.swapWith!;
    final move = await _ref
        .read(weekPlanActionsProvider)
        .move(proposal.slot.day, to);
    final planner = _ref.read(plannerActionsProvider);
    final accepted = _ref.read(plannedWeekProvider)?.isAccepted ?? false;
    if (accepted) await planner.swap(proposal.slot.day, to);
    await _answer(proposal, ProposalAnswer.swapped);
    return () async {
      if (move != null) await _ref.read(weekPlanActionsProvider).undoMove(move);
      if (accepted) await planner.swap(proposal.slot.day, to);
      await _answer(proposal, null);
    };
  }

  /// Keeps [proposal] from being offered again; the forecast still shows
  /// the day as it is.
  Future<void> decline(ProgramProposal proposal) =>
      _answer(proposal, ProposalAnswer.declined);

  Future<void> _answer(ProgramProposal proposal, ProposalAnswer? answer) {
    final activity = proposal.activity;
    return _ref
        .read(plannedSessionRepositoryProvider)
        .save(
          activity.copyWith(
            activity: activity.activity!.answered(proposal.key, answer),
          ),
        );
  }
}

/// Makes the program day the lifter accepted lighter once its workout is
/// started, whichever screen started it: on the first workout of the
/// program day on the day the answer is about, the sets [lighterFor] says
/// are taken out (the lifter can add them back), and the answer becomes
/// applied so that it happens once.
final lighterDayApplierProvider = Provider<void>((ref) {
  ref.listen(trainingLogProvider, (_, next) async {
    final log = next.value;
    final run = ref.read(runStateProvider).value;
    if (log == null || run == null) return;
    for (final activity in ref.read(plannedActivitiesProvider)) {
      for (final MapEntry(key: key, value: answer)
          in activity.activity!.answers.entries) {
        if (answer != ProposalAnswer.lighter) continue;
        final day = CalendarDay.tryParse(key.replaceFirst('day:', ''));
        if (day == null) continue;
        final workout = log
            .where(
              (w) =>
                  w.position != null &&
                  w.position!.programId == run.run.program.id &&
                  CalendarDay.of(w.startedAt) == day,
            )
            .firstOrNull;
        final lighter = lighterFor(activity, day);
        if (workout == null || lighter == null) continue;
        final position = workout.position!;
        final plan = run.progress.plan(position.weekNumber, position.dayId);
        final sessions = ref.read(workoutSessionRepositoryProvider);
        for (final MapEntry(key: slotId, value: cut) in lighterRemovals(
          plan,
          run.exercises,
          lighter,
        ).entries) {
          await sessions.setRemovedSets(
            workout.id,
            exerciseId: cut.exerciseId,
            slotId: slotId,
            removedSets: {SetType.working: cut.removed},
          );
        }
        await ref
            .read(plannedSessionRepositoryProvider)
            .save(
              activity.copyWith(
                activity: activity.activity!.answered(
                  key,
                  ProposalAnswer.applied,
                ),
              ),
            );
      }
    }
  });
});
