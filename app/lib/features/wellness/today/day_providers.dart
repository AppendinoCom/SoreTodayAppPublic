import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/history_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/settings/app_focus.dart';
import '../../../domain/today/wellness_today.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in.dart';
import '../../../domain/wellness/check_in_prompt.dart';
import '../../../domain/wellness/focus_day_line.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/readiness_advice.dart';
import '../../../domain/wellness/readiness_plan.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../domain/wellness/strain.dart';
import '../../../domain/wellness/tonight.dart';
import '../check_in/check_in_providers.dart';
import '../readiness/readiness_providers.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';

/// The Day hero of Wellness focus Today (docs/APP_FOCUS.md 3.2, 1): this
/// morning's Readiness, or its Sleep score alone, the night, the check-in
/// behind it and the day's line (3.3).
class DayHeroView {
  const DayHeroView({
    required this.day,
    required this.sleep,
    required this.asksCheckIn,
    this.readiness,
    this.line,
    this.checkIn,
  });

  final CalendarDay day;
  final Readiness? readiness;
  final SleepDay sleep;

  /// The line of [focusDayLineOf] in Wellness focus; `null` says nothing.
  final ReadinessLine? line;

  /// Today's check-in is on and unanswered: the hero carries *Check in*.
  final bool asksCheckIn;

  /// Today's answers, when given.
  final CheckIn? checkIn;

  /// A number to lead with: a Readiness, or a Sleep score alone.
  bool get hasScore => readiness != null || sleep.score != null;
}

final dayHeroViewProvider = Provider<DayHeroView>((ref) {
  final today = ref.watch(wellnessTodayProvider);
  final view = ref.watch(readinessViewProvider(today));
  final readiness = view.readiness;
  final history = ref.watch(readinessHistoryProvider);
  return DayHeroView(
    day: today,
    readiness: readiness,
    sleep: view.sleep,
    asksCheckIn: ref.watch(todayCheckInCardProvider) == CheckInCard.ask,
    checkIn: ref.watch(checkInOfProvider(today)),
    line: readiness == null
        ? null
        : focusDayLineOf(
            focus: AppFocus.wellness,
            readiness: readiness,
            hardSessionPlanned: false,
            liftingPlanned: false,
            cardioPlanned: false,
            holdZone: inHoldZone(readiness),
            load: view.load.status,
            sleepDebt: view.sleep.bank.debt,
            before: history.bandsBefore(today, 2),
          ),
  );
});

/// Tonight's bedtime, sleep needed and debt (3.2, 3).
final tonightProvider = Provider<Tonight>(
  (ref) => tonightOf(
    ref.watch(sleepInputsProvider),
    ref.watch(wellnessTodayProvider),
  ),
);

/// *This week*: the seven days that end today, each with its Readiness
/// band and hours asleep (3.2, 6).
final wellnessWeekProvider = Provider<List<WeekNight>>((ref) {
  final history = ref.watch(readinessHistoryProvider);
  final inputs = ref.watch(sleepInputsProvider);
  return wellnessWeekOf(
    ref.watch(wellnessTodayProvider),
    bandOf: (day) => history.on(day)?.band,
    asleepOf: (day) => inputs.nightOf(day)?.asleepMinutes,
  );
});

/// What the health store and the log say about today's movement (3.2, 4).
class DayActivity {
  const DayActivity({this.steps, this.activeEnergy, this.strain = 0});

  final int? steps;

  /// Kilocalories.
  final double? activeEnergy;

  /// Today's Strain so far, as shown.
  final int strain;

  bool get hasMovement => (steps ?? 0) > 0 || (activeEnergy ?? 0) > 0;
}

final dayActivityProvider = Provider<DayActivity>((ref) {
  final today = ref.watch(wellnessTodayProvider);
  final days = ref.watch(wellnessDaysProvider).value ?? const [];
  final stored = days.firstWhereOrNull((d) => d.day == today);
  return DayActivity(
    steps: stored?.steps,
    activeEnergy: stored?.activeEnergy,
    strain: dayStrainOf(ref.watch(dayLoadsProvider), today).shown,
  );
});

/// The days of the log's sessions, for the Body card's recovering
/// muscles (3.2, 5).
final sessionDaysProvider = Provider<List<CalendarDay>>((ref) {
  final log = ref.watch(trainingLogProvider).value ?? const [];
  return [for (final workout in log) CalendarDay.of(workout.startedAt)];
});

/// Whether the connect card's *Not now* still holds today (T4).
final connectSnoozedProvider = Provider<bool>((ref) {
  final notNow = ref.watch(prefsProvider).value?.wellness.connectNotNow;
  return connectSnoozedOn(notNow, ref.watch(wellnessTodayProvider));
});
