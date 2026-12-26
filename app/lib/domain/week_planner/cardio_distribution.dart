import 'dart:math' as math;

import '../cardio/after_lifting.dart';
import '../cardio/cardio_load.dart';
import '../cardio/cardio_shape.dart';
import 'cardio_needs.dart';
import 'planned_session.dart';
import 'planner_input.dart';
import 'week_board.dart';

/// No session of its own shorter than this: less is folded into the
/// other sessions of the week.
const minStandaloneMinutes = 20;

/// A session of its own grows to at most this share of its usual length
/// when it takes minutes over from the rest of the week.
const standaloneStretch = 1.5;

/// A piece of the week's cardio with its day ([WeekBoard] index).
typedef CardioPlacement = ({int day, CardioNeed need});

/// Hands out what the week's cardio target still needs
/// ([WeekPlannerInput.cardioBudget]) once the lifting has its days:
///
/// 1. The lifter's own cardio planned from today on counts first: the
///    app fills only the difference.
/// 2. A block after lifting on each lifting day without other cardio,
///    in day order, when that kind is on: easy zone 2 at its length, at
///    most [legDayBlockMinutes] after a leg-heavy session.
/// 3. The rest as sessions of their own on days without lifting, when
///    that kind is on: of the standalone length, the last one shorter
///    but not under [minStandaloneMinutes]; a smaller remainder is folded
///    into the other sessions. Hard ones first, on the days
///    [WeekBoard.cardioPenalty] allows; a hard one no day allows is
///    planned easy instead.
/// 4. Minutes no day can take (no free day, or the kind is off) go onto
///    the blocks and sessions planned, each up to its cap; what still
///    does not fit is left out, and the week's totals show it.
List<CardioPlacement> distributeCardio(
  WeekBoard board,
  WeekPlannerInput input,
) {
  final budget = input.cardioBudget;
  var left = budget.minutesLeft - ownPlannedMinutes(input);
  if (left <= 0) return const [];
  final blocks = <CardioPlacement>[];
  if (budget.afterLifting case final block?) {
    for (final day in _liftingDays(board)) {
      if (left < minAfterLiftingMinutes) break;
      final cap = board.legsAt(day) ? legDayBlockMinutes : block.minutes;
      final minutes = math.min(math.min(block.minutes, cap), left);
      blocks.add((day: day, need: block.copyWith(minutes: minutes)));
      left -= minutes;
    }
  }
  final sessions = <CardioPlacement>[];
  if (budget.easy case final easy? when left >= minStandaloneMinutes) {
    final placed = _placeSessions(board, budget, easy, _lengths(left, easy));
    sessions.addAll(placed);
    left -= placed.fold(0, (sum, p) => sum + p.need.minutes);
  }
  final all = [...blocks, ...sessions];
  if (left > 0) _fold(all, left, budget, board);
  return all;
}

/// Minutes of the lifter's own cardio planned from today to Sunday, not
/// skipped: what the app does not plan again.
int ownPlannedMinutes(WeekPlannerInput input) => input.fixed
    .where(
      (s) =>
          s.kind == PlannedKind.cardio &&
          !s.isSkipped &&
          s.day.isSameWeek(input.today) &&
          !s.day.isBefore(input.today),
    )
    .fold(0, (sum, s) => sum + plannedMinutesOf(s));

/// About how long a planned item is: its minutes, else its distance at
/// an easy pace of its activity; 0 when neither is known.
int plannedMinutesOf(PlannedSession session) {
  if (session.minutes case final minutes?) return minutes;
  final km = session.activity?.distanceKm;
  final modality = session.cardio?.modality;
  if (km == null || modality == null) return 0;
  return CardioDose.planned(
    modality: modality,
    intensity: CardioIntensity.ofZone(session.activity!.effort.zone),
    km: km,
  ).minutes.round();
}

/// The lifting days from today on that can take a block: lifting still
/// to do there, no other cardio on the day.
Iterable<int> _liftingDays(WeekBoard board) => board.open.where(
  (i) =>
      board.strength[i] != null &&
      board.cardio[i] == 0 &&
      !board.reserved[i] &&
      !(i == board.todayIndex && (board.liftedToday || board.cardioToday)),
);

/// [left] minutes as sessions of [easy]'s length: the last one shorter
/// when it is at least [minStandaloneMinutes], else its minutes spread
/// over the others.
List<int> _lengths(int left, CardioNeed easy) {
  final length = easy.minutes;
  final count = left ~/ length;
  final rest = left % length;
  if (count == 0) return [left];
  if (rest >= minStandaloneMinutes) {
    return [for (var i = 0; i < count; i++) length, rest];
  }
  return [
    for (var i = 0; i < count; i++)
      length + rest ~/ count + (i < rest % count ? 1 : 0),
  ];
}

/// Places sessions of [lengths] minutes, hard ones first, each on the
/// day that costs least; one with no day is not placed.
List<CardioPlacement> _placeSessions(
  WeekBoard board,
  CardioBudget budget,
  CardioNeed easy,
  List<int> lengths,
) {
  final placed = <CardioPlacement>[];
  for (final (k, minutes) in lengths.indexed) {
    final hard = budget.hard;
    CardioNeed? need;
    int? day;
    if (hard != null && k < budget.hardCount) {
      need = hard.copyWith(minutes: math.min(minutes, hard.minutes));
      day = _bestDay(board, need, allowed: clashPenalty);
    }
    if (day == null) {
      need = easy.copyWith(minutes: minutes);
      day = _bestDay(board, need);
    }
    if (day == null) continue;
    board.cardio[day]++;
    if (need!.isHard) board.hardCardio[day] = true;
    placed.add((day: day, need: need));
  }
  return placed;
}

/// The cheapest day for a session of its own of [need]: never a lifting
/// day, nor one that costs [allowed] or more.
int? _bestDay(WeekBoard board, CardioNeed need, {int allowed = broken}) {
  int? best;
  var bestScore = allowed;
  for (final day in board.open) {
    if (board.strength[day] != null) continue;
    final score = board.cardioPenalty(need, day);
    if (score < bestScore) {
      best = day;
      bestScore = score;
    }
  }
  return best;
}

/// Puts [left] minutes onto the planned pieces: sessions of their own up
/// to [standaloneStretch] of their length, then blocks up to the most a
/// block may be ([afterLiftingRange]); a leg day's block stays at
/// [legDayBlockMinutes].
void _fold(
  List<CardioPlacement> pieces,
  int left,
  CardioBudget budget,
  WeekBoard board,
) {
  int capOf(CardioPlacement p) {
    if (!p.need.afterLifting) {
      final usual = budget.easy?.minutes ?? p.need.minutes;
      return math.min(standaloneRange.max, (usual * standaloneStretch).round());
    }
    return board.legsAt(p.day) ? legDayBlockMinutes : afterLiftingRange.max;
  }

  final order = [
    ...pieces.indexed.where((e) => !e.$2.need.afterLifting),
    ...pieces.indexed.where((e) => e.$2.need.afterLifting),
  ];
  for (final (i, piece) in order) {
    if (left <= 0) break;
    final room = capOf(piece) - piece.need.minutes;
    if (room <= 0) continue;
    final more = math.min(room, left);
    pieces[i] = (
      day: piece.day,
      need: piece.need.copyWith(minutes: piece.need.minutes + more),
    );
    left -= more;
  }
}
