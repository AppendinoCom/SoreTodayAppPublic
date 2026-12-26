import 'exercise_sessions.dart';

/// One run through a program: the program and its cycle.
typedef ProgramCycle = ({String programId, int cycle});

/// Which workouts of an exercise's history to show: all of them, those of
/// one program cycle (and, in it, of one week), or those outside any
/// program.
class HistoryFilter {
  const HistoryFilter.all() : cycle = null, week = null, isOutside = false;

  const HistoryFilter.outsidePrograms()
    : cycle = null,
      week = null,
      isOutside = true;

  const HistoryFilter.cycle(ProgramCycle this.cycle, {this.week})
    : isOutside = false;

  /// The program cycle shown; `null` for all workouts or those outside.
  final ProgramCycle? cycle;

  /// The week of [cycle] shown; `null` for all its weeks.
  final int? week;

  /// Only the workouts that belong to no program.
  final bool isOutside;

  bool get isActive => cycle != null || isOutside;

  bool matches(ExerciseSession session) {
    final position = session.position;
    if (isOutside) return position == null;
    final cycle = this.cycle;
    if (cycle == null) return true;
    return position != null &&
        position.programId == cycle.programId &&
        position.cycle == cycle.cycle &&
        (week == null || position.weekNumber == week);
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryFilter &&
      other.cycle == cycle &&
      other.week == week &&
      other.isOutside == isOutside;

  @override
  int get hashCode => Object.hash(cycle, week, isOutside);
}

/// What an exercise's history can be filtered by: the program cycles it
/// was trained in, newest first, the weeks of each, and whether some of it
/// was trained outside any program.
class HistoryFilterOptions {
  HistoryFilterOptions.of(Iterable<ExerciseSession> sessions) {
    final latest = <ProgramCycle, DateTime>{};
    var outside = false;
    for (final session in sessions) {
      final position = session.position;
      if (position == null) {
        outside = true;
        continue;
      }
      final cycle = (programId: position.programId, cycle: position.cycle);
      (_weeks[cycle] ??= <int>{}).add(position.weekNumber);
      final seen = latest[cycle];
      if (seen == null || session.at.isAfter(seen)) {
        latest[cycle] = session.at;
      }
    }
    hasOutside = outside;
    cycles = latest.keys.toList()
      ..sort((a, b) => latest[b]!.compareTo(latest[a]!));
  }

  /// Every program cycle of the history, the one trained last first.
  late final List<ProgramCycle> cycles;

  /// Some of the history belongs to no program.
  late final bool hasOutside;

  final _weeks = <ProgramCycle, Set<int>>{};

  /// The weeks of [cycle] in the history, in order.
  List<int> weeksOf(ProgramCycle cycle) =>
      (_weeks[cycle]?.toList() ?? <int>[])..sort();

  /// Whether filtering can narrow the history at all: more than one cycle,
  /// a cycle next to workouts outside, or one cycle over several weeks.
  bool get canNarrow =>
      cycles.length + (hasOutside ? 1 : 0) > 1 ||
      (cycles.length == 1 && weeksOf(cycles.single).length > 1);

  /// [filter] as far as this history still has what it names: a cycle or
  /// week no longer in it falls back to all workouts or all weeks.
  HistoryFilter fit(HistoryFilter filter) {
    final cycle = filter.cycle;
    if (filter.isOutside) {
      return hasOutside ? filter : const HistoryFilter.all();
    }
    if (cycle == null) return filter;
    if (!cycles.contains(cycle)) return const HistoryFilter.all();
    final week = filter.week;
    return week == null || weeksOf(cycle).contains(week)
        ? filter
        : HistoryFilter.cycle(cycle);
  }
}

/// The sessions of [sessions] that [filter] lets through, in their order.
List<ExerciseSession> filterHistory(
  Iterable<ExerciseSession> sessions,
  HistoryFilter filter,
) => [
  for (final session in sessions)
    if (filter.matches(session)) session,
];
