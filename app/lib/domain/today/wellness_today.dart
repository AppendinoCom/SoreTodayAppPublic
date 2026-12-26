import '../week_plan/calendar_day.dart';
import '../wellness/readiness.dart';

/// What leads Today in Wellness focus (docs/APP_FOCUS.md 3.2 and 3.4).
enum DayHero {
  /// T1, T2, T4: the day's Readiness (or its Sleep score alone) with its
  /// facts, and *Check in* or the day's line under it.
  score,

  /// A source is there and earlier days have numbers, but last night has
  /// none yet (the watch has not synced, the check-in is still open).
  noNight,

  /// T3: nothing came in yet, ever this week: what fills in, and when.
  firstMorning,

  /// T5: neither a health source nor the check-in: the two ways to start.
  setup,

  /// The scores (or *Readiness on Today*) are switched off in Profile →
  /// Wellness: no hero; the cards under it stay.
  hidden,
}

/// The cards of Wellness focus Today, top to bottom (3.2).
enum DayCard {
  /// A workout left open, which Wellness focus otherwise never shows
  /// (part 6): finish or discard it.
  openWorkout,
  hero,

  /// T4: *Connect Apple Health* with *Not now*.
  connect,
  energy,
  tonight,
  activity,
  body,
  week,
}

/// Everything the choice of [dayHeroOf] and [dayCardsOf] reads, gathered
/// by the screen from the settings, today's wellness day, the health read
/// state, the check-in and the log.
class DayInputs {
  const DayInputs({
    required this.connected,
    required this.checkInOn,
    required this.scoresShown,
    required this.hasScore,
    required this.hadScoreBefore,
    this.energyShown = true,
    this.hasEnergy = false,
    this.tonightShown = true,
    this.activityShown = true,
    this.activityToday = false,
    this.connectSnoozed = false,
    this.workoutOpen = false,
  });

  /// A health store is connected.
  final bool connected;

  /// The morning check-in is on.
  final bool checkInOn;

  /// Sleep and Readiness are shown (the `scores` switch; *Readiness on
  /// Today* does not hide the hero in Wellness focus).
  final bool scoresShown;

  /// Today has a Readiness or a Sleep score.
  final bool hasScore;

  /// One of the days before today in [wellnessWeekDays] had a score.
  final bool hadScoreBefore;

  /// The Energy switch.
  final bool energyShown;

  /// Energy can be worked out (a Readiness and a wake time).
  final bool hasEnergy;

  /// The Tonight switch (Decision 8).
  final bool tonightShown;

  /// The Activity today switch (Decision 8).
  final bool activityShown;

  /// Steps, active energy or a session came in today.
  final bool activityToday;

  /// *Not now* on the connect card less than [connectSnoozeDays] ago.
  final bool connectSnoozed;

  /// A workout is in progress (Wellness focus came by sync, part 6).
  final bool workoutOpen;

  /// Something tells the app about the day: a health store or the
  /// check-in.
  bool get hasSource => connected || checkInOn;
}

/// The days *This week* shows, today the last.
const wellnessWeekDays = 7;

/// How long *Not now* puts the connect card away (3.4, T4).
const connectSnoozeDays = 30;

/// The hero for [inputs] (3.4): the setup without any source (T5); the
/// score when today has one; the first morning when no day of the week
/// had one (T3); otherwise the night not in yet.
DayHero dayHeroOf(DayInputs inputs) {
  if (!inputs.hasSource) return DayHero.setup;
  if (!inputs.scoresShown) return DayHero.hidden;
  if (inputs.hasScore) return DayHero.score;
  return inputs.hadScoreBefore ? DayHero.noNight : DayHero.firstMorning;
}

/// The cards of Today in Wellness focus, in order (3.2, 3.4). T5 shows
/// the setup and Body only; T3 the first morning, Activity when it came
/// in, and Body. Activity hides with nothing and no health source.
List<DayCard> dayCardsOf(DayInputs inputs) {
  final hero = dayHeroOf(inputs);
  final daily = hero != DayHero.setup && hero != DayHero.firstMorning;
  final activity =
      inputs.activityShown &&
      (inputs.activityToday ||
          (inputs.connected && hero != DayHero.firstMorning));
  return [
    if (inputs.workoutOpen) DayCard.openWorkout,
    if (hero != DayHero.hidden) DayCard.hero,
    if (!inputs.connected && inputs.checkInOn && !inputs.connectSnoozed)
      DayCard.connect,
    if (daily && inputs.energyShown && inputs.hasEnergy) DayCard.energy,
    if (daily && inputs.tonightShown) DayCard.tonight,
    if (activity && hero != DayHero.setup) DayCard.activity,
    DayCard.body,
    if (daily) DayCard.week,
  ];
}

/// Whether *Not now* on the connect card, said on [notNow] (`null`:
/// never), still holds on [today].
bool connectSnoozedOn(CalendarDay? notNow, CalendarDay today) =>
    notNow != null && notNow.daysUntil(today) < connectSnoozeDays;

/// Whether the Body card names the muscles still recovering (3.2, 5):
/// only with a session in the log within the last seven days.
bool recoveringShown(Iterable<CalendarDay> sessionDays, CalendarDay today) =>
    sessionDays.any(
      (day) => !day.isAfter(today) && day.daysUntil(today) < wellnessWeekDays,
    );

/// One day of *This week*.
class WeekNight {
  const WeekNight({required this.day, this.band, this.asleepMinutes});

  final CalendarDay day;

  /// The day's Readiness band; `null` without a score.
  final ReadinessBand? band;

  /// Minutes asleep in the night that ended on the day.
  final int? asleepMinutes;

  bool get isEmpty => band == null && asleepMinutes == null;
}

/// The [wellnessWeekDays] days that end on [today], oldest first, each
/// with its Readiness band and hours asleep.
List<WeekNight> wellnessWeekOf(
  CalendarDay today, {
  required ReadinessBand? Function(CalendarDay day) bandOf,
  required int? Function(CalendarDay day) asleepOf,
}) => [
  for (var i = wellnessWeekDays - 1; i >= 0; i--)
    WeekNight(
      day: today.addDays(-i),
      band: bandOf(today.addDays(-i)),
      asleepMinutes: asleepOf(today.addDays(-i)),
    ),
];

/// Whether a day before today in [week] had a score or a night.
bool hadNightBefore(List<WeekNight> week, CalendarDay today) =>
    week.any((night) => night.day != today && !night.isEmpty);
