import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_providers.dart';
import '../../data/providers.dart';
import '../../domain/today/today_hero_state.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../program/program.dart';
import '../week_planner/week_planner.dart';
import 'today_outlook_provider.dart';

export '../../domain/today/today_hero_state.dart';

/// The card at the top of Today; `null` while what it is made from loads.
final todayHeroProvider = Provider<TodayHeroState?>((ref) {
  final outlook = ref.watch(todayOutlookProvider);
  final log = ref.watch(trainingLogProvider).value;
  final runLoad = ref.watch(runStateProvider);
  if (outlook == null || log == null || !runLoad.hasValue) return null;
  final run = runLoad.value;
  final today = CalendarDay.of(ref.watch(clockProvider)());
  return todayHeroState(
    outlook: outlook,
    program: run == null
        ? ProgramStanding.none
        : run.run.isPaused
        ? ProgramStanding.paused
        : run.progress.next == null
        ? ProgramStanding.cycleDone
        : ProgramStanding.following,
    hasTrained: log.isNotEmpty,
    proposalPending: ref.watch(proposalOnProvider(today)) != null,
  );
});

/// The workout Today's card shows in progress, if it shows one: the
/// floating bar gives way to it on Today.
final todayHeroWorkoutIdProvider = Provider<String?>(
  (ref) => switch (ref.watch(todayHeroProvider)) {
    HeroInProgress(:final session) => session.workoutId,
    _ => null,
  },
);
