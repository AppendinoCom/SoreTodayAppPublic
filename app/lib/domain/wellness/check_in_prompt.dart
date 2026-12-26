import '../settings/wellness_prefs.dart';
import '../week_plan/calendar_day.dart';
import 'check_in.dart';
import 'wellness_day.dart';

/// What a screen shows of the check-in for a day (docs/WELLNESS.md §6.2).
enum CheckInCard {
  /// Nothing.
  none,

  /// The card with *Check in* (today) or *Add check-in* (a past day).
  ask,

  /// The answers with *Change* (Wellness tab only).
  answers,
}

/// Whether the check-in card can ask for [day] at all: Wellness and the
/// daily check-in are on and the lifter did not put it away for that day.
bool _mayAsk(WellnessPrefs prefs, CalendarDay day) =>
    prefs.active &&
    prefs.dailyCheckIn &&
    !prefs.checkInSkipped.contains(day.toIso());

/// The card on Today for [today]: it asks while today's check-in is not
/// answered and is gone once it is (the soreness line then carries the
/// answer).
CheckInCard todayCheckInCard(
  WellnessPrefs prefs,
  CalendarDay today,
  CheckIn? answered,
) => answered == null && _mayAsk(prefs, today)
    ? CheckInCard.ask
    : CheckInCard.none;

/// The card on the Wellness tab for [day] (today or a past day; never a
/// day to come): the answers while its switch is on, otherwise the card
/// that asks.
CheckInCard tabCheckInCard(
  WellnessPrefs prefs,
  CalendarDay day,
  CalendarDay today,
  CheckIn? answered,
) {
  if (!prefs.active || day.isAfter(today)) return CheckInCard.none;
  if (answered != null) {
    return prefs.checkInShown ? CheckInCard.answers : CheckInCard.none;
  }
  return _mayAsk(prefs, day) ? CheckInCard.ask : CheckInCard.none;
}

/// The questions the sheet asks beyond the three, from what the health
/// store has for the night before the day ([stored], `null` without a
/// stored day).
class CheckInQuestions {
  const CheckInQuestions({
    required this.night,
    required this.restingHr,
    required this.hrv,
  });

  factory CheckInQuestions.of(WellnessDay? stored) => CheckInQuestions(
    night: stored?.sleep == null,
    restingHr: stored?.nightHr == null,
    hrv: stored?.hrv == null,
  );

  /// Bedtime, wake time and sleep quality: no main sleep was read.
  final bool night;

  /// The optional typed resting heart rate: the store has none.
  final bool restingHr;

  /// The optional typed HRV: the store has none.
  final bool hrv;
}

/// The days put away with *Not today* after [day] is added: the most
/// recent [WellnessPrefs.skippedDaysKept], so the setting never grows.
List<String> skippedWith(Set<String> skipped, CalendarDay day) {
  final days = {...skipped, day.toIso()}.toList()..sort();
  final keep = WellnessPrefs.skippedDaysKept;
  return days.length <= keep ? days : days.sublist(days.length - keep);
}
