import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/load_points.dart';
import 'package:soretoday/domain/wellness/readiness_day.dart';
import 'package:soretoday/domain/wellness/score_snapshot.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import 'workout_builders.dart';

/// The day of the snapshot in `fixtures/wellness-snapshot.json`.
final snapshotDay = CalendarDay(2026, 12, 14);

/// Made-up nights, answers and workouts, not a real lifter's: 40 nights
/// from a watch, a check-in each morning, six weeks of training and a
/// session still planned today. The zones are those of a resting rate of
/// 54 and a maximum of 183.
SnapshotInputs snapshotLifter({
  TodayPlanned? today,
  int goal = 480,
  List<WellnessDay>? days,
  List<CheckIn>? checkIns,
  List<Workout>? workouts,
  bool knowsZones = true,
  List<int> zones = const [131, 144, 157, 170],
}) {
  final log = workouts ?? snapshotWorkouts();
  final loads = dayLoadsOf(log, _exercises);
  final sessions = <CalendarDay, List<SessionLoad>>{};
  for (final workout in log) {
    sessions
        .putIfAbsent(CalendarDay.of(workout.startedAt), () => [])
        .add(sessionLoadOf(workout, _exercises));
  }
  return SnapshotInputs(
    history: ReadinessHistory(
      sleep: SleepInputs(
        days: {for (final day in days ?? snapshotNights()) day.day: day},
        checkIns: {
          for (final answer in checkIns ?? snapshotCheckIns())
            answer.day: answer,
        },
        loadPoints: (day) => loads[day]?.total ?? 0,
        goal: goal,
        birthYear: 1990,
      ),
      loads: loads,
    ),
    sessions: sessions,
    trainingMinutes: {
      for (final day in sessions.keys) day: 60.0 * sessions[day]!.length,
    },
    logStart: sessions.isEmpty
        ? null
        : sessions.keys.reduce((a, b) => a.isBefore(b) ? a : b),
    today: today,
    zones: knowsZones
        ? (zones: HeartZones(zones), from: ZonesFrom.reserve)
        : null,
  );
}

final snapshotPlanned = TodayPlanned(
  day: snapshotDay,
  expectedStrain: 72.4,
  lifting: true,
  name: 'Upper A',
);

const _exercises = {
  'bench-press': Exercise(
    id: 'bench-press',
    name: 'Bench Press',
    primaryMuscles: ['Chest'],
  ),
  'running': Exercise(
    id: 'running',
    name: 'Running',
    inputMode: SetInputMode.distance,
  ),
};

List<Workout> snapshotWorkouts() => [
  for (var back = 42; back >= 0; back--)
    if (back % 2 == 0)
      workoutOn(snapshotDay.addDays(-back).at(8, 0), {
        'bench-press': [
          for (var set = 0; set < 6 + back % 3 * 2; set++)
            loggedSet(80, 8, rir: set == 0 ? 5 : 2),
        ],
        // Every second session ends with a run: with the minutes in each
        // zone, or with the time alone.
        if (back % 4 == 0)
          'running': [
            LoggedSet(
              type: SetType.working,
              index: 0,
              loggedAt: snapshotDay.at(12, 0),
              meters: 3000,
              seconds: 1200,
              cardio: back % 8 == 0
                  ? const CardioMetrics(zoneSeconds: [60, 540, 420, 180, 0])
                  : null,
            ),
          ],
      }, id: 'workout-$back'),
];

List<WellnessDay> snapshotNights() => [
  for (var back = 39; back >= 0; back--)
    _night(snapshotDay.addDays(-back), back),
];

WellnessDay _night(CalendarDay day, int back) {
  final from = day.addDays(-1).at(23, 5 + back % 4 * 5);
  final asleep = back == 0 ? 402 : 430 + back % 5 * 12;
  final to = from.add(Duration(minutes: asleep + 28));
  return WellnessDay(
    day: day,
    sleep: NightSleep(
      start: from,
      end: to,
      asleepFrom: from.add(const Duration(minutes: 9)),
      asleepTo: to.subtract(const Duration(minutes: 4)),
      asleepMinutes: asleep,
      inBedMinutes: asleep + 28,
      awakeMinutes: 15,
      awakenings: 1 + back % 2,
      hasStages: true,
      deepMinutes: 58 + back % 4 * 4,
      remMinutes: 84 + back % 3 * 7,
      lightMinutes: asleep - 58 - back % 4 * 4 - 84 - back % 3 * 7,
    ),
    hrv: back == 0 ? 58.5 : 57 + back % 4 * 2.5,
    hrvKind: HrvKind.sdnn,
    nightHr: back == 0 ? 53.4 : 52 + back % 3 * 1.2,
    restingKind: RestingKind.night,
    dayHr: 68 + back % 3 * 1.5,
    respiratoryRate: back == 0 ? 17.4 : 14.1 + back % 3 * 0.3,
    spo2: 96.5 + back % 2 * 0.4,
    temperature: 35.9 + back % 3 * 0.1,
    temperatureKind: TemperatureKind.celsius,
    steps: 7200 + back % 5 * 600,
    activeEnergy: 420 + back % 5 * 30,
    vo2max: back % 10 == 0 ? 44.2 + back / 40 : null,
  );
}

List<CheckIn> snapshotCheckIns() => [
  for (var back = 20; back >= 0; back--)
    CheckIn(
      day: snapshotDay.addDays(-back),
      soreness: 2 + back % 2,
      rested: back == 0 ? 3 : 4,
      stress: back == 0 ? 3 : 2,
      answeredAt: DateTime.utc(
        2026,
        12,
        14,
        6,
        30,
      ).subtract(Duration(days: back)),
    ),
];
