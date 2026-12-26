import '../model/week_kind.dart';
import '../week_plan/calendar_day.dart';
import 'cardio_distribution.dart';
import 'cardio_needs.dart';
import 'planned_session.dart';
import 'planner_input.dart';
import 'strength_load.dart';
import 'week_board.dart';
import 'week_edits.dart';

export 'planned_session.dart';
export 'planner_input.dart';

/// The rest of the week of [WeekPlannerInput.today], from today to
/// Sunday: lifting, cardio and rest days, each with why it is where it is.
/// Deterministic: the same input gives the same week.
///
/// 1. Lifting on a fixed weekday (the program's schedule, the lifter's
///    week plan) stays there.
/// 2. The other lifting goes, in its order, on the days that cost least
///    ([WeekBoard.strengthPenalty]): never the same big muscles on days in
///    a row, few days in a row, not on muscles still tired today, and at
///    least [PlannerSettings.minRestDays] days with nothing (days already
///    behind count).
/// 3. Cardio, hard first, then the long session, then easy ones, each on
///    the day that costs least ([WeekBoard.cardioPenalty]): hard never with
///    or the day before heavy legs, the long one on a day without lifting,
///    easy ones on free days while rest days allow, else after lifting.
/// 4. The week's cardio target ([WeekPlannerInput.cardioBudget]) as
///    [distributeCardio] hands it out: the lifter's own cardio first,
///    then blocks after lifting, then sessions of their own.
/// 5. The open days left empty are rest days.
///
/// The lifter's own activities ([WeekPlannerInput.fixed]) are on the
/// board before all that and come out as they went in: lifting and
/// cardio go around them, never heavy legs with or the day before one
/// hard on the legs, nothing on a rest day they keep.
///
/// What does not fit (more lifting than days, cardio with every day
/// taken) is left out.
List<PlannedSession> planWeek(WeekPlannerInput input) {
  final board = WeekBoard(input);
  final placed = <int, List<_Placed>>{};
  void put(int day, _Placed item) => (placed[day] ??= []).add(item);

  final open = board.openForStrength.toSet();
  final flexible = <StrengthCandidate>[];
  for (final candidate in input.strength) {
    final index = (candidate.weekday ?? 0) - 1;
    if (candidate.isFixed && open.contains(index)) {
      board.strength[index] = candidate.load;
      put(index, _Placed.strength(candidate));
      open.remove(index);
    } else if (!candidate.isFixed) {
      flexible.add(candidate);
    }
  }
  final days = _bestDays(board, open.toList()..sort(), flexible);
  for (final (k, day) in days.indexed) {
    board.strength[day] = flexible[k].load;
    put(day, _Placed.strength(flexible[k]));
  }
  for (final need in input.cardio) {
    final day = _bestCardioDay(board, need);
    if (day == null) continue;
    board.cardio[day]++;
    if (need.isHard) board.hardCardio[day] = true;
    put(day, _Placed.cardio(need));
  }
  for (final (:day, :need) in distributeCardio(board, input)) {
    put(day, _Placed.cardio(need));
  }
  return [
    for (final i in board.open) ..._sessionsOf(board, i, placed[i], input),
    for (final item in input.fixed)
      if (item.day.isSameWeek(input.today) && !item.day.isBefore(input.today))
        item,
  ]..sort(byDayAndOrder);
}

/// The days for [flexible] lifting, in order, out of [open]: the cheapest
/// choice, the earliest of equals. Fewer days than sessions take only as
/// many sessions as there are days.
List<int> _bestDays(
  WeekBoard board,
  List<int> open,
  List<StrengthCandidate> flexible,
) {
  // The empty open days that must stay empty for the rest days.
  final emptyOpen = open.where(board.isEmpty).length;
  final keep = board.minRest - (board.restDays - emptyOpen);
  final allowed = open.length - (keep > 0 ? keep : 0);
  final count = flexible.length < allowed ? flexible.length : allowed;
  if (count <= 0) return const [];
  List<int>? best;
  var bestScore = 0;
  for (final days in _choose(open, count)) {
    for (final (k, day) in days.indexed) {
      board.strength[day] = flexible[k].load;
    }
    final score = board.strengthPenalty();
    for (final day in days) {
      board.strength[day] = null;
    }
    if (best == null || score < bestScore) {
      best = days;
      bestScore = score;
    }
  }
  return best!;
}

/// Every choice of [count] of [items], in order, earliest first.
Iterable<List<int>> _choose(List<int> items, int count, [int from = 0]) sync* {
  if (count == 0) {
    yield const [];
    return;
  }
  for (var i = from; i <= items.length - count; i++) {
    for (final rest in _choose(items, count - 1, i + 1)) {
      yield [items[i], ...rest];
    }
  }
}

int? _bestCardioDay(WeekBoard board, CardioNeed need) {
  int? best;
  var bestScore = broken;
  for (final day in board.open) {
    final score = board.cardioPenalty(need, day);
    if (score < bestScore) {
      best = day;
      bestScore = score;
    }
  }
  return best;
}

List<PlannedSession> _sessionsOf(
  WeekBoard board,
  int index,
  List<_Placed>? items,
  WeekPlannerInput input,
) {
  final day = board.days[index];
  final first = board.fixedOrder[index];
  if (items == null || items.isEmpty) {
    final hasDone = index == board.todayIndex && !board.isEmpty(index);
    if (hasDone || first > 0) return const [];
    return [
      PlannedSession(
        id: _id(day, 0),
        day: day,
        kind: PlannedKind.rest,
        reason: _restReason(board, index),
      ),
    ];
  }
  final ordered = [
    ...items.where((i) => i.strength != null),
    ...items.where((i) => i.cardio != null),
  ];
  final lifting = items.any((i) => i.strength != null);
  return [
    for (final (k, item) in ordered.indexed)
      item.session(
        _id(day, first + k),
        day,
        first + k,
        input.weekKind,
        withLifting: lifting,
      ),
  ];
}

/// Why an empty day rests: after a hard day, before one, or just to rest.
PlanReason _restReason(WeekBoard board, int index) {
  bool hard(int i) =>
      board.hardCardioAt(i) ||
      (board.strengthAt(i)?.regions.isNotEmpty ?? false);
  if (hard(index - 1)) return PlanReason.restAfterHard;
  if (hard(index + 1)) return PlanReason.restBeforeHard;
  return PlanReason.restDay;
}

String _id(CalendarDay day, int order) => 'plan-${day.toIso()}-$order';

/// A lifting candidate or a cardio need with a day.
class _Placed {
  _Placed.strength(StrengthCandidate this.strength) : cardio = null;
  _Placed.cardio(CardioNeed this.cardio) : strength = null;

  final StrengthCandidate? strength;
  final CardioNeed? cardio;

  PlannedSession session(
    String id,
    CalendarDay day,
    int order,
    WeekKind weekKind, {
    required bool withLifting,
  }) {
    final lifting = strength;
    if (lifting != null) {
      return PlannedSession(
        id: id,
        day: day,
        kind: PlannedKind.strength,
        order: order,
        title: lifting.title,
        minutes: lifting.minutes,
        reason: lifting.plan.easyWeek != null
            ? PlanReason.easyWeek
            : lifting.reason,
        strength: lifting.plan,
      );
    }
    final need = cardio!;
    return PlannedSession(
      id: id,
      day: day,
      kind: PlannedKind.cardio,
      order: order,
      minutes: need.minutes,
      reason: need.reason,
      cardio: CardioItem(
        type: need.type,
        // At the gym to lift anyway: its machine rather than outside.
        modality: (withLifting ? need.inGym : null) ?? need.modality,
        zone: need.zone,
        afterLifting: need.afterLifting,
      ),
    );
  }
}

/// The load a planned session puts on the week, for a lifting session
/// whose candidate is gone (a stored plan read back).
StrengthLoad loadOfSession(PlannedSession session) {
  final plan = session.strength;
  if (plan?.focus case final focus?) return loadOfFocus(focus);
  return StrengthLoad(const {}, legHeavy: plan?.legHeavy ?? false);
}
