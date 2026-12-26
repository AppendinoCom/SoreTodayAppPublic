import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_stats.dart';
import 'package:soretoday/domain/cardio/cardio_zone_stats.dart';
import 'package:soretoday/domain/cardio/weekly_mix.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';

import 'shared_cases.dart';

final Json _file = sharedFile('cardio-progress');

final DateTime _now = DateTime.parse('${_file['today']! as String} 18:00');

final Map<String, Exercise> _exercises = {
  for (final MapEntry(:key, :value) in (_file['exercises']! as Json).entries)
    key: _exercise(key, value! as Json),
};

Exercise _exercise(String id, Json json) => Exercise(
  id: id,
  name: json['name']! as String,
  libraryId: json['libraryId'] as String?,
  inputMode: json['inputMode'] == null
      ? null
      : SetInputMode.fromJson(json['inputMode'] as String?),
);

LoggedSet _set(int index, Json json, DateTime at) => LoggedSet(
  type: SetType.working,
  index: index,
  loggedAt: at,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
  cardio: CardioMetrics.fromJson(json['cardio']),
);

Workout _workout(Json json) {
  final at = DateTime.parse(json['startedAt']! as String).toLocal();
  final plan = json['plan'] as Json?;
  return Workout(
    id: json['workoutId']! as String,
    startedAt: at,
    plan: plan == null ? null : Routine.fromJson(plan),
    exercises: [
      WorkoutExercise(
        exerciseId: json['exerciseId']! as String,
        slotId: json['slotId'] as String?,
        sets: [
          for (final (i, set) in casesOf(json, 'sets').indexed)
            _set(i, set, at),
        ],
      ),
    ],
  );
}

List<CardioActivity> _log(String name) => cardioActivities(
  casesOf(_file['logs']! as Json, name).map(_workout),
  _exercises,
);

double _round(double value, int digits) =>
    double.parse(value.toStringAsFixed(digits));

String _day(DateTime at) => at.toIso8601String().substring(0, 10);

Json _activity(CardioActivity a) => {
  'workout': a.workoutId,
  'modality': a.modality.id,
  'seconds': a.seconds,
  'meters': a.meters,
  'hard': a.isHard,
  'heart_rate': a.heartRate,
  'zone_seconds': a.zoneSeconds,
  'target_zone': a.targetZone,
};

List<Json> _weeks(List<CardioActivity> log) {
  final count = (_file['week_starts']! as List<Object?>).length;
  final zones = zoneWeeks(log, now: _now, weeks: count);
  return [
    for (final (i, week) in cardioWeeks(log, now: _now, weeks: count).indexed)
      {
        'start': _day(week.weekStart),
        'seconds': week.seconds,
        'meters': week.meters,
        'zone_seconds': zones[i].seconds,
      },
  ];
}

List<Json> _modalities(List<CardioActivity> log) => [
  for (final MapEntry(key: modality, value: total) in totalsByModality(
    log,
  ).entries)
    {
      'modality': modality.id,
      'seconds': total.seconds,
      'meters': total.meters,
      'sessions': total.sessions,
      'pace': [
        for (final point in paceTrend(log, modality)) _round(point.pace, 3),
      ],
      'best': [
        for (final best in bestEfforts(log, modality))
          {'meters': best.meters, 'seconds': best.seconds},
      ],
      'longest': _top(log, modality).longest?.workoutId,
      'farthest': _top(log, modality).farthest?.workoutId,
    },
];

({CardioActivity? longest, CardioActivity? farthest}) _top(
  List<CardioActivity> log,
  Object modality,
) => longestSessions(log.where((a) => a.modality == modality));

/// The shared paces without the workout they are of: the app keeps the day.
List<Object?> _withoutWorkouts(List<Json> modalities) => [
  for (final m in modalities)
    {
      ...m,
      'pace': [
        for (final p in (m['pace']! as List<Object?>).cast<Json>()) p['pace'],
      ],
    },
];

void main() {
  for (final c in casesOf(_file, 'progress')) {
    test('the log "${c['log']}"', () {
      final log = _log(c['log']! as String);
      expect(log.map(_activity).toList(), c['activities']);
      expect(_weeks(log), c['weeks']);
      final share = onTarget(log);
      expect(share == null ? null : _round(share, 6), c['on_target']);
      expect(_modalities(log), _withoutWorkouts(casesOf(c, 'modalities')));
    });
  }

  for (final c in casesOf(_file, 'weeks')) {
    test('the week of ${c['goal']} ${c['json']} after "${c['log']}"', () {
      final log = _log(c['log']! as String);
      final prefs = CardioPrefs.fromJson(
        c['json'],
        goal: TrainingGoal.values.byName(c['goal']! as String),
      );
      final mix = weeklyMix(prefs, log, _now);
      expect({
        'easy': mix.easy,
        'hard': mix.hard,
        'minutes': mix.minutes,
        'after_lifting': mix.afterLiftingMinutes,
        'session': mix.sessionMinutes,
        'weeks_before': mix.weekIndex,
        'easy_start': mix.isEasyStart,
      }, c['mix']);
      final done = weekProgress(log, mix, _now);
      expect({
        'easy': done.easyDone,
        'hard': done.hardDone,
        'minutes': done.minutesDone,
        'meters': done.metersDone,
      }, c['done']);
      expect(weekCardioTarget(prefs, WeekKind.normal), c['target']);
      expect(weekCardioTarget(prefs, WeekKind.deload), c['target_deload']);
    });
  }
}
