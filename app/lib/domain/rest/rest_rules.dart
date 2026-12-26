import '../model/planned_set.dart';
import '../model/slot.dart';
import '../workout_sheet.dart';
import '../workout_sheet/sheet_progress.dart';

/// Why a rest runs; the timer names itself after it.
enum RestKind { warmup, set, superset, manual }

/// A rest to take: how long and of which kind.
class RestPlan {
  const RestPlan(this.seconds, this.kind);

  final int seconds;
  final RestKind kind;

  @override
  bool operator ==(Object other) =>
      other is RestPlan && other.seconds == seconds && other.kind == kind;

  @override
  int get hashCode => Object.hash(seconds, kind);

  @override
  String toString() => 'RestPlan($seconds s, ${kind.name})';
}

/// What follows a logged set.
class RestDecision {
  const RestDecision({this.rest, this.openNow});

  static const none = RestDecision();

  /// The rest to start, if any.
  final RestPlan? rest;

  /// The exercise (sheet key) to move to right away: the next one of a
  /// superset, or, when a round ends, its first one with sets left, for
  /// the next round (the superset's rest runs meanwhile).
  final String? openNow;
}

/// Rest after a warm-up set that names none.
const defaultWarmupRestSeconds = 15;

/// Rest of the manual timer when the plan names none.
const defaultRestSeconds = 90;

/// What happens after [line] of [sheet] was logged. [sheets] is the workout
/// with that set already in it.
///
/// - Only a set logged for the first time counts; an edit starts nothing.
/// - A warm-up set rests its own time (15 s when the plan names none).
/// - A working set rests its own time, or [defaultRestSeconds] when the
///   plan names none (as in a workout without a plan); a rest of 0 is no
///   rest. The last one starts none when set extensions follow: those
///   come right away.
/// - A cardio (distance) set, its warm-up too, rests only when the plan
///   names a rest: a run or a row is not followed by a set rest.
/// - A set extension rests its own time when it has one (myo-reps); the
///   last one otherwise rests like the first working set.
/// - In a superset a working set starts no rest but moves on to the next
///   exercise; after the last exercise, once every one has done that set,
///   the round starts over at once at the first exercise with sets left,
///   while the superset's rest runs.
/// - With the timer off nothing rests, but a superset still moves on.
RestDecision restAfterSet({
  required List<ExerciseSheet> sheets,
  required ExerciseSheet sheet,
  required SetLine line,
  required bool isFirstLog,
  required bool timerEnabled,
}) {
  if (!isFirstLog) return RestDecision.none;
  RestDecision rest(int? seconds, RestKind kind) =>
      timerEnabled && seconds != null && seconds > 0
      ? RestDecision(rest: RestPlan(seconds, kind))
      : RestDecision.none;

  if (line.isWarmup) {
    final planned = line.planned?.restSeconds ?? 0;
    if (sheet.inputMode == SetInputMode.distance) {
      return rest(planned, RestKind.warmup);
    }
    return rest(
      planned > 0 ? planned : defaultWarmupRestSeconds,
      RestKind.warmup,
    );
  }
  if (line.isExtension) {
    final own = line.planned?.restSeconds ?? 0;
    if (own > 0) return rest(own, RestKind.set);
    final moreFollow = _linesAfter(
      sheet,
      line,
    ).any((later) => later.isExtension && !later.isLogged);
    return moreFollow
        ? RestDecision.none
        : rest(_firstWorkingRest(sheet) ?? defaultRestSeconds, RestKind.set);
  }
  final members = supersetMembers(sheets, sheet);
  if (members.isNotEmpty) {
    return _afterSupersetSet(members, sheet, line, timerEnabled);
  }
  if (sheet.inputMode == SetInputMode.distance) {
    return rest(line.planned?.restSeconds, RestKind.set);
  }
  final later = _linesAfter(sheet, line);
  final isLastWorking = !later.any((l) => l.type == SetType.working);
  final extensionsFollow = later.any((l) => l.isExtension && !l.isLogged);
  if (isLastWorking && extensionsFollow) return RestDecision.none;
  return rest(line.planned?.restSeconds ?? defaultRestSeconds, RestKind.set);
}

RestDecision _afterSupersetSet(
  List<ExerciseSheet> members,
  ExerciseSheet sheet,
  SetLine line,
  bool timerEnabled,
) {
  final position = members.indexWhere((member) => member.key == sheet.key);
  for (final next in members.skip(position + 1)) {
    if (!next.isClosed) return RestDecision(openNow: next.key);
  }
  // The round is over once every exercise has done this set (or has no
  // such set, or was passed on or completed early).
  final roundDone = members.every(
    (member) =>
        member.isClosed ||
        !member.lines.any(
          (l) =>
              l.type == SetType.working && l.index == line.index && !l.isLogged,
        ),
  );
  if (!roundDone) return RestDecision.none;
  final nextRound = members
      .where((member) => !member.isSettled)
      .firstOrNull
      ?.key;
  final seconds = [
    for (final member in members) member.slot?.supersetRestSeconds ?? 0,
    line.planned?.restSeconds ?? 0,
  ].reduce((a, b) => a > b ? a : b);
  if (!timerEnabled || seconds <= 0) return RestDecision(openNow: nextRound);
  return RestDecision(
    rest: RestPlan(seconds, RestKind.superset),
    openNow: nextRound,
  );
}

/// The rest the manual timer of [sheet] runs: that of its first working
/// set, of its superset, or 90 s when the plan names none.
RestPlan manualRest(ExerciseSheet sheet) {
  final own = _firstWorkingRest(sheet) ?? 0;
  final superset = sheet.slot?.supersetRestSeconds ?? 0;
  final seconds = own > 0 ? own : superset;
  return RestPlan(seconds > 0 ? seconds : defaultRestSeconds, RestKind.manual);
}

int? _firstWorkingRest(ExerciseSheet sheet) {
  for (final line in sheet.lines) {
    if (line.type == SetType.working) return line.planned?.restSeconds;
  }
  return null;
}

Iterable<SetLine> _linesAfter(ExerciseSheet sheet, SetLine line) {
  final at = sheet.lines.indexWhere(
    (l) => l.type == line.type && l.index == line.index,
  );
  return sheet.lines.skip(at + 1);
}
