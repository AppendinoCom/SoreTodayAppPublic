import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../../support/training_app.dart';

/// Today in the training harness.
final readinessToday = CalendarDay.of(trainingNow);

Future<void> setPrefs(AppDatabase db, Map<String, Object> values) async {
  final settings = SettingsRepository(db);
  for (final entry in values.entries) {
    await settings.put(entry.key, entry.value);
  }
}

/// Wellness on, with or without the daily check-in.
Future<void> wellnessOn(
  AppDatabase db, {
  bool checkIn = false,
  Map<String, Object> more = const {},
}) => setPrefs(db, {
  WellnessPrefs.keyEnabled: true,
  WellnessPrefs.keyDailyCheckIn: checkIn,
  ...more,
});

NightSleep _night(CalendarDay day, int asleepMinutes) {
  final end = day.at(7, 0);
  final start = end.subtract(Duration(minutes: asleepMinutes + 20));
  return NightSleep(
    start: start,
    end: end,
    asleepFrom: start.add(const Duration(minutes: 10)),
    asleepTo: end.subtract(const Duration(minutes: 10)),
    asleepMinutes: asleepMinutes,
    inBedMinutes: asleepMinutes + 20,
    awakeMinutes: 20,
    awakenings: 1,
    hasStages: false,
  );
}

/// [nights] watch nights before today, HRV about 60 ms and night heart
/// rate about 53, then today's night with [hrv], [nightHr] and
/// [asleepMinutes].
Future<void> watchNights(
  AppDatabase db, {
  int nights = 25,
  double hrv = 60,
  double nightHr = 53,
  int asleepMinutes = 450,
}) async {
  final repository = WellnessRepository(db);
  for (var back = nights; back >= 1; back--) {
    final day = readinessToday.addDays(-back);
    await repository.put(
      WellnessDay(
        day: day,
        sleep: _night(day, 450),
        hrv: back.isEven ? 57 : 63,
        hrvKind: HrvKind.sdnn,
        nightHr: back.isEven ? 52 : 54,
        restingKind: RestingKind.night,
      ),
      trainingNow,
    );
  }
  await repository.put(
    WellnessDay(
      day: readinessToday,
      sleep: _night(readinessToday, asleepMinutes),
      hrv: hrv,
      hrvKind: HrvKind.sdnn,
      nightHr: nightHr,
      restingKind: RestingKind.night,
    ),
    trainingNow,
  );
}

/// Today's answers; 1 is good, 5 bad for soreness and stress, rested the
/// other way round.
Future<void> answerToday(
  AppDatabase db, {
  int soreness = 2,
  int rested = 4,
  int stress = 2,
}) => CheckInRepository(db).save(
  CheckIn(
    day: readinessToday,
    soreness: soreness,
    rested: rested,
    stress: stress,
    answeredAt: trainingNow,
    bedtime: const ClockTime(23, 0),
    wakeTime: const ClockTime(7, 0),
    sleepQuality: 4,
  ),
);
