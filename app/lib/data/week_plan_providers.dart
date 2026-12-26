import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/model/routine.dart';
import '../domain/week_plan/calendar_day.dart';
import '../domain/week_plan/week_plan.dart';
import 'providers.dart';
import 'routine_providers.dart';
import 'week_plan_repository.dart';

final weekPlanRepositoryProvider = Provider(
  (ref) => WeekPlanRepository(ref.watch(databaseProvider)),
);

/// The lifter's week as it stands today: the standing plan, this week's
/// moves, which days were trained and the routines the plan refers to.
class WeekState {
  const WeekState({
    required this.today,
    required this.plan,
    required this.moves,
    required this.trained,
    required this.routines,
  });

  final CalendarDay today;

  /// The standing week, without routines that are gone.
  final WeekPlan plan;

  /// This week's moves, in the order they were made.
  final List<DayMove> moves;

  /// Days of this week a workout was started on.
  final Set<CalendarDay> trained;

  /// The lifter's routines by id, in their order.
  final Map<String, Routine> routines;

  List<PlannedDay> get schedule => weekSchedule(plan, moves, today);

  PlannedDay get todayPlan => schedule[today.weekday - 1];

  Routine? routineOf(PlannedDay day) =>
      day.routineId == null ? null : routines[day.routineId];

  bool isTrained(CalendarDay day) => trained.contains(day);

  bool get hasMoves => moves.isNotEmpty;
}

/// The week as it stands, kept current as the plan, a move, a routine or a
/// workout changes.
final weekStateProvider = StreamProvider<WeekState>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(weekPlanRepositoryProvider);
  final routines = ref.watch(routineRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<WeekState> load() async {
    final today = CalendarDay.of(clock());
    final stored = {
      for (final entry in await routines.all()) entry.routine.id: entry.routine,
    };
    final week = today.week;
    return WeekState(
      today: today,
      plan: (await repository.plan()).onlyRoutines(stored.keys.toSet()),
      moves: currentMoves(await repository.moves(), today),
      trained: await repository.trainedDays(week.first, week.last),
      routines: stored,
    );
  }

  yield await load();
  await for (final _ in repository.changes()) {
    yield await load();
  }
});

/// What the lifter can do with their week.
final weekPlanActionsProvider = Provider(
  (ref) => WeekPlanActions(
    ref.watch(weekPlanRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

class WeekPlanActions {
  WeekPlanActions(this._repository, this._clock);

  final WeekPlanRepository _repository;
  final DateTime Function() _clock;

  /// Puts [routineId] on [weekday] of the standing week; `null` rests.
  Future<void> setDay(int weekday, String? routineId) =>
      _repository.setDay(weekday, routineId);

  /// Trains the workout of [from] on [to] this week and gives back the
  /// move kept. Does nothing (and gives back `null`) when the move is not
  /// allowed today.
  Future<DayMove?> move(CalendarDay from, CalendarDay to) async {
    final now = _clock();
    if (!canMove(from: from, to: to, today: CalendarDay.of(now))) return null;
    final move = DayMove(from: from, to: to, movedAt: now);
    await _repository.addMove(move);
    return move;
  }

  /// Takes back [move] alone; the week's other moves stay.
  Future<void> undoMove(DayMove move) => _repository.removeMove(move);

  /// Puts this week back the way the standing week has it.
  Future<void> undoMoves() =>
      _repository.clearWeek(CalendarDay.of(_clock()).weekStart);
}
