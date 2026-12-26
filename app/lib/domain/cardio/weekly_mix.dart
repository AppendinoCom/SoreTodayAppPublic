import 'dart:math' as math;

import '../stats/periods.dart';
import 'cardio_log.dart';
import 'cardio_prefs.dart';
import 'session_builder.dart';

/// The cardio of one week: its target in minutes, how much of it goes
/// to blocks after lifting, and how many sessions of their own (easy and
/// hard) make the rest.
class WeeklyMix {
  const WeeklyMix({
    required this.easy,
    required this.hard,
    required this.minutes,
    required this.weekIndex,
    this.afterLiftingMinutes = 0,
    this.sessionMinutes = 30,
    this.isEasyStart = false,
  });

  /// Sessions of their own, easy and hard.
  final int easy;
  final int hard;

  /// The week's target (`CardioPrefs.weeklyMinutes`); 0 when no cardio
  /// is planned.
  final int minutes;

  /// The share of [minutes] the blocks after lifting are counted on.
  final int afterLiftingMinutes;

  /// Minutes of one session of its own.
  final int sessionMinutes;

  /// Weeks in a row with cardio before this one, from 0.
  final int weekIndex;

  /// A first week of cardio, or the first back after [easyStartBreakWeeks]
  /// or more without: easy sessions only, no hard one.
  final bool isEasyStart;

  int get sessions => easy + hard;

  /// Minutes of each easy session: the length of a session of its own.
  int easyMinutes(int hardMinutes) => easy == 0 ? 0 : sessionMinutes;
}

/// How many weeks in a row before the week of [now] had cardio, up to 12.
int cardioWeekStreak(Iterable<CardioActivity> history, DateTime now) {
  final weeks = {for (final a in history) weekStartOf(a.at)};
  var streak = 0;
  var week = addWeeks(weekStartOf(now), -1);
  while (streak < 12 && weeks.contains(week)) {
    streak++;
    week = addWeeks(week, -1);
  }
  return streak;
}

/// Weeks without cardio before a week starts easy again.
const easyStartBreakWeeks = 2;

/// Whether the [easyStartBreakWeeks] weeks before the week of [now] had no
/// cardio at all: a first week, or a return after a break.
bool isEasyStartWeek(Iterable<CardioActivity> history, DateTime now) {
  final start = weekStartOf(now);
  final from = addWeeks(start, -easyStartBreakWeeks);
  return !history.any((a) => !a.at.isBefore(from) && a.at.isBefore(start));
}

/// Minutes of cardio in the week starting [weekStart].
int minutesInWeek(Iterable<CardioActivity> history, DateTime weekStart) {
  final end = addWeeks(weekStart, 1);
  final seconds = history
      .where((a) => !a.at.isBefore(weekStart) && a.at.isBefore(end))
      .fold(0, (sum, a) => sum + a.seconds);
  return (seconds / 60).round();
}

/// The hard sessions of a week for [prefs] and [sessions] sessions of
/// their own.
int _hardOf(CardioPrefs prefs, int sessions) {
  if (prefs.focus == RunFocus.beginner || sessions < 2) return 0;
  if (prefs.goal.isLiftingFirst) return sessions >= 3 ? 1 : 0;
  final racing = prefs.focus == RunFocus.fiveK || prefs.focus == RunFocus.tenK;
  if (racing || prefs.goal == CardioGoal.loseFat) {
    return sessions >= 4 ? 2 : 1;
  }
  return 1;
}

/// Lifting days a week the mix counts on when it is not told
/// ([weeklyMix]).
const usualLiftingDays = 3;

/// The cardio week of [now] for [prefs] after [history], with
/// [liftingDays] lifting days to hang blocks after lifting on. The
/// target is the lifter's; the blocks take their share first, the rest
/// is sessions of their own of the standalone length. Hard sessions only
/// among those, never in a first week or the first after a break.
WeeklyMix weeklyMix(
  CardioPrefs prefs,
  Iterable<CardioActivity> history,
  DateTime now, {
  int liftingDays = usualLiftingDays,
}) {
  final minutes = prefs.plansCardio ? prefs.weeklyMinutes : 0;
  final after = prefs.afterLifting.on
      ? math.min(minutes, liftingDays * prefs.afterLifting.minutes)
      : 0;
  final left = minutes - after;
  final length = prefs.standalone.minutes;
  final sessions = !prefs.standalone.on || left <= 0
      ? 0
      : math.max(1, (left / length).round());
  final isEasyStart = isEasyStartWeek(history, now);
  final hard = isEasyStart ? 0 : math.min(sessions, _hardOf(prefs, sessions));
  return WeeklyMix(
    easy: sessions - hard,
    hard: hard,
    minutes: minutes,
    afterLiftingMinutes: after,
    sessionMinutes: length,
    weekIndex: cardioWeekStreak(history, now),
    isEasyStart: isEasyStart,
  );
}

/// What a week has done so far against its [mix].
class WeekProgress {
  const WeekProgress({
    required this.mix,
    required this.easyDone,
    required this.hardDone,
    required this.minutesDone,
    required this.metersDone,
  });

  final WeeklyMix mix;
  final int easyDone;
  final int hardDone;

  /// Every minute of cardio of the week, blocks after lifting included.
  final int minutesDone;
  final num metersDone;

  int get hardLeft => math.max(0, mix.hard - hardDone);
  int get easyLeft => math.max(0, mix.easy - easyDone);
  int get sessionsDone => easyDone + hardDone;

  /// Minutes still missing to the target.
  int get minutesLeft => math.max(0, mix.minutes - minutesDone);

  /// The week's target is met.
  bool get isDone => minutesLeft == 0;
}

/// The week of [now] in [history] against [mix]. A session counts as hard
/// when its plan was; any other as easy.
WeekProgress weekProgress(
  Iterable<CardioActivity> history,
  WeeklyMix mix,
  DateTime now,
) {
  final start = weekStartOf(now);
  final end = addWeeks(start, 1);
  var easy = 0, hard = 0, seconds = 0;
  num meters = 0;
  for (final a in history) {
    if (a.at.isBefore(start) || !a.at.isBefore(end)) continue;
    seconds += a.seconds;
    meters += a.meters;
    if (a.isHard) {
      hard++;
    } else {
      easy++;
    }
  }
  return WeekProgress(
    mix: mix,
    easyDone: easy,
    hardDone: hard,
    minutesDone: (seconds / 60).round(),
    metersDone: meters,
  );
}
