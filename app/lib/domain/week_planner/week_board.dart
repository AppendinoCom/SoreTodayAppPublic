import '../cardio/cardio_context.dart';
import '../cardio/cardio_session.dart';
import '../library/muscles.dart';
import '../recovery/recovery.dart';
import '../week_plan/calendar_day.dart';
import 'activity_demand.dart';
import 'cardio_needs.dart';
import 'planned_session.dart';
import 'planner_input.dart';
import 'program_proposals.dart';
import 'strength_load.dart';

/// A penalty no placement should pay: it breaks a rule.
const broken = 1000;

/// Two sessions for the same big muscles on days in a row.
const clashPenalty = 100;

/// Lifting on days in a row for different muscles: fine, not ideal.
const backToBackPenalty = 4;

/// Three lifting days in a row.
const threeInARowPenalty = 15;

/// Lifting today with its muscles still under [tiredLegs] fresh.
const tiredTodayPenalty = 50;

/// Lifting on a later day its muscles are forecast under [tiredLegs]
/// fresh on (`forecastOn`): the lifter's own activities before it leave
/// them tired.
const tiredAheadPenalty = 30;

/// The week being planned: what each of its seven days (Monday first)
/// already has, done or placed. Index 0 is Monday.
class WeekBoard {
  WeekBoard(WeekPlannerInput input)
    : today = input.today,
      days = input.today.week,
      minRest = input.settings.minRestDays,
      recovery = input.recovery,
      forecast = input.forecast {
    for (final done in input.done) {
      final index = done.day.weekday - 1;
      if (!done.day.isSameWeek(today) || done.day.isAfter(today)) continue;
      if (done.strength case final load?) {
        strength[index] = load;
        if (index == todayIndex) liftedToday = true;
      }
      cardio[index] += done.cardioCount;
      hardCardio[index] = hardCardio[index] || done.hardCardio;
      if (index == todayIndex && done.cardioCount > 0) cardioToday = true;
    }
    for (final item in input.fixed) {
      if (!item.day.isSameWeek(today) || item.day.isBefore(today)) continue;
      _putFixed(item.day.weekday - 1, item);
    }
  }

  /// The lifter's own [item] on day [i]: a rest day keeps the day free, a
  /// strength session is lifting there, anything else is cardio whose
  /// demand on the legs the lifting around it heeds.
  void _putFixed(int i, PlannedSession item) {
    fixedOrder[i] = item.order + 1 > fixedOrder[i]
        ? item.order + 1
        : fixedOrder[i];
    if (item.isSkipped) return;
    final demand = demandOf(item);
    switch (item.kind) {
      case PlannedKind.rest:
        reserved[i] = true;
      case PlannedKind.strength:
        strength[i] = StrengthLoad(const {
          ...majorRegions,
        }, legHeavy: demand.legs >= 0.5);
      case PlannedKind.cardio:
        cardio[i]++;
        hardCardio[i] = hardCardio[i] || item.isHard || demand.isHardOnLegs;
        if (demand.legs > legDemand[i]) legDemand[i] = demand.legs;
    }
    if (item.importance.protects) {
      switch (partOf(item)) {
        case ProtectedPart.legs:
          keyLegs[i] = true;
        case ProtectedPart.upper:
          keyUpper[i] = true;
        case null:
      }
    }
  }

  final CalendarDay today;
  final List<CalendarDay> days;
  final int minRest;
  final RecoveryState? recovery;
  final Map<CalendarDay, RecoveryState> forecast;

  final strength = List<StrengthLoad?>.filled(7, null);
  final cardio = List<int>.filled(7, 0);
  final hardCardio = List<bool>.filled(7, false);

  /// Days the lifter keeps for rest: nothing goes on them.
  final reserved = List<bool>.filled(7, false);

  /// How hard the lifter's own activities are on the legs, 0 to 1.
  final legDemand = List<double>.filled(7, 0);

  /// Days with a key activity or a race on the legs / the upper body: the
  /// two days before stay free of heavy work for that part.
  final keyLegs = List<bool>.filled(7, false);
  final keyUpper = List<bool>.filled(7, false);

  /// Whether a key activity on [part] is on day [i] or one of the two
  /// after it.
  bool keyWithin2(int i, ProtectedPart part) {
    final days = part == ProtectedPart.legs ? keyLegs : keyUpper;
    for (var d = i; d <= i + 2 && d < 7; d++) {
      if (d >= 0 && days[d]) return true;
    }
    return false;
  }

  /// The order after the lifter's own items of each day; 0 without any.
  final fixedOrder = List<int>.filled(7, 0);

  /// Whether the lifter already lifted / did cardio today.
  bool liftedToday = false;
  bool cardioToday = false;

  int get todayIndex => today.weekday - 1;

  /// The days from today to Sunday.
  Iterable<int> get open sync* {
    for (var i = todayIndex; i < 7; i++) {
      yield i;
    }
  }

  bool isEmpty(int i) => strength[i] == null && cardio[i] == 0;

  /// Days of the week with nothing in them, past ones included.
  int get restDays => [for (var i = 0; i < 7; i++) i].where(isEmpty).length;

  /// The days lifting can still go on: open, without lifting yet.
  List<int> get openForStrength => [
    for (final i in open)
      if (strength[i] == null &&
          !reserved[i] &&
          !(i == todayIndex && liftedToday))
        i,
  ];

  StrengthLoad? strengthAt(int i) => i >= 0 && i < 7 ? strength[i] : null;

  int cardioAt(int i) => i >= 0 && i < 7 ? cardio[i] : 0;

  bool hardCardioAt(int i) => i >= 0 && i < 7 && hardCardio[i];

  bool legsAt(int i) => strengthAt(i)?.legHeavy ?? false;

  /// How fresh the legs are today, 0 to 1.
  double get legsToday => recovery?.freshnessOfRegion(MuscleRegion.legs) ?? 1.0;

  /// What the lifting of the week costs as [strength] stands: clashes,
  /// days in a row, tired muscles today and rest days missing.
  int strengthPenalty() {
    var score = 0;
    for (var i = 0; i < 6; i++) {
      final a = strength[i], b = strength[i + 1];
      if (a == null || b == null) continue;
      score += a.clashesWith(b) ? clashPenalty : backToBackPenalty;
      if (i < 5 && strength[i + 2] != null) score += threeInARowPenalty;
    }
    final now = strength[todayIndex];
    if (now != null && !liftedToday && _freshness(now, recovery) < tiredLegs) {
      score += tiredTodayPenalty;
    }
    for (var i = todayIndex + 1; i < 7; i++) {
      final lifting = strength[i];
      final state = forecast[days[i]];
      if (lifting != null &&
          state != null &&
          _freshness(lifting, state) < tiredLegs) {
        score += tiredAheadPenalty;
      }
    }
    if (restDays < minRest) score += broken * (minRest - restDays);
    return score + _aroundActivities();
  }

  double _legDemandAt(int i) => i >= 0 && i < 7 ? legDemand[i] : 0;

  /// Heavy legs with, or the day before, an activity hard on the legs
  /// clash; the day after it costs a little. Other lifting on such a day
  /// costs a little too. Heavy work for the part a key activity loads in
  /// the 48 hours before it ([isHeavyFor]) clashes as well.
  int _aroundActivities() {
    var score = 0;
    for (var i = 0; i < 7; i++) {
      final lifting = strength[i];
      if (lifting == null) continue;
      for (final part in ProtectedPart.values) {
        if (isHeavyFor(lifting, part) && keyWithin2(i, part)) {
          score += clashPenalty;
        }
      }
      final hardSameDay = _legDemandAt(i) >= hardOnLegs;
      if (!lifting.legHeavy) {
        if (hardSameDay) score += 10;
        continue;
      }
      if (hardSameDay || _legDemandAt(i + 1) >= hardOnLegs) {
        score += clashPenalty;
      }
      if (_legDemandAt(i - 1) >= hardOnLegs) score += 25;
    }
    return score;
  }

  /// The least fresh of the big regions [load] trains in [state].
  double _freshness(StrengthLoad load, RecoveryState? state) {
    if (state == null) return 1;
    var least = 1.0;
    for (final region in load.regions.where(majorRegions.contains)) {
      final fresh = state.freshnessOfRegion(region);
      if (fresh < least) least = fresh;
    }
    return least;
  }

  /// What putting [need] on day [i] costs. A day with cardio already, or
  /// today when cardio is done, is [broken].
  int cardioPenalty(CardioNeed need, int i) {
    if (cardio[i] > 0 || reserved[i] || (i == todayIndex && cardioToday)) {
      return broken;
    }
    var score = 0;
    final lifting = strength[i];
    if (lifting == null && restDays <= minRest) score += broken;
    if (need.isHard) {
      score += _hardPenalty(i);
    } else if (need.type == CardioSessionType.long) {
      if (lifting != null) score += 40;
      if (legsAt(i + 1)) score += 20;
      if (hardCardioAt(i - 1) || hardCardioAt(i + 1)) score += 20;
      if (i >= 5) score -= 5;
    } else {
      if (lifting != null) score += lifting.legHeavy ? 10 : 6;
      // Easy legs the day after a leg day or a hard one; next to an
      // upper-body day is fine too.
      if (hardCardioAt(i - 1) || legsAt(i - 1)) score -= 3;
      if (_upperAt(i - 1) || _upperAt(i + 1)) score -= 2;
      if (cardioAt(i - 1) > 0) score += 3;
      if (cardioAt(i + 1) > 0) score += 3;
    }
    return score;
  }

  /// Lifting that is not leg-heavy on day [i].
  bool _upperAt(int i) {
    final lifting = strengthAt(i);
    return lifting != null && !lifting.legHeavy;
  }

  /// Hard cardio: never with, the day before or the day after heavy legs
  /// (after a leg day only easy), not next to another hard session, not
  /// on tired legs.
  int _hardPenalty(int i) {
    var score = 0;
    final lifting = strength[i];
    if (lifting != null) score += lifting.legHeavy ? clashPenalty : 30;
    if (legsAt(i + 1)) score += clashPenalty;
    if (legsAt(i - 1)) score += clashPenalty;
    if (hardCardioAt(i - 1) || hardCardioAt(i + 1)) score += 60;
    if (i == todayIndex && legsToday < tiredLegs) score += clashPenalty;
    if (!keyLegs[i] && keyWithin2(i, ProtectedPart.legs)) score += 60;
    return score;
  }
}
