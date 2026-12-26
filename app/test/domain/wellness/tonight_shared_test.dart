import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/load_points.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/tonight.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';

import '../cardio/shared_cases.dart';

final Json _file = sharedFile('tonight');
final CalendarDay _today = _day(_file['today']! as String);

CalendarDay _day(String text) => CalendarDay.of(DateTime.parse('$text 12:00'));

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

LoggedSet _set(int index, Json json) => LoggedSet(
  type: SetType.fromJson(json['type'] as String?),
  index: index,
  loggedAt: DateTime(2026, 12, 16, 10),
  reps: json['reps'] as int?,
  weight: json['weight'] as num?,
  weightText: json['weightText'] as String?,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
  rir: json['rir'] as num?,
  cardio: CardioMetrics.fromJson(json['cardio']),
);

/// Each exercise in a workout of its own, as only one plan fits a workout.
Workout _workout(Json json) => Workout(
  id: json['exerciseId']! as String,
  startedAt: DateTime(2026, 12, 16, 10),
  plan: json['plan'] == null ? null : Routine.fromJson(json['plan']! as Json),
  exercises: [
    WorkoutExercise(
      exerciseId: json['exerciseId']! as String,
      slotId: json['slotId'] as String?,
      sets: [
        for (final (i, set) in casesOf(json, 'sets').indexed) _set(i, set),
      ],
    ),
  ],
);

CheckIn _checkIn(CalendarDay day, Json json) => CheckIn(
  day: day,
  soreness: 2,
  rested: 4,
  stress: 2,
  answeredAt: DateTime(2026, 12, 16, 8),
  bedtime: ClockTime.tryParse(json['bedtime']),
  wakeTime: ClockTime.tryParse(json['wakeTime']),
);

SleepInputs _inputs(Json json) {
  final days = {
    for (final MapEntry(:key, :value) in (json['days']! as Json).entries)
      _day(key): value! as Json,
  };
  return SleepInputs(
    days: {
      for (final MapEntry(:key, :value) in days.entries)
        if (value['document'] case final Json document)
          key: WellnessDay.fromJson(key, document),
    },
    checkIns: {
      for (final MapEntry(:key, :value) in days.entries)
        if (value['checkIn'] case final Json checkIn)
          key: _checkIn(key, checkIn),
    },
    loadPoints: (day) =>
        day == _today ? (json['loadPoints']! as num).toDouble() : 0,
    goal: json['goal']! as int,
  );
}

String? _clock(int? minute) =>
    minute == null ? null : ClockTime(minute ~/ 60, minute % 60).toText();

void main() {
  group('load points of a day', () {
    for (final json in casesOf(_file, 'loads')) {
      test(json['name']! as String, () {
        final loads = dayLoadsOf(
          casesOf(json, 'done').map(_workout),
          _exercises,
        );
        expect(loads[_today]!.total, closeTo(json['points']! as num, 1e-9));
      });
    }
  });

  group('tonight', () {
    for (final json in casesOf(_file, 'nights')) {
      test(json['name']! as String, () {
        final tonight = tonightOf(_inputs(json), _today);
        expect(
          {
            'needed': tonight.neededMinutes,
            'debt': tonight.debtMinutes,
            'bedtime': _clock(tonight.bedtimeMinute),
          },
          {
            'needed': json['needed'],
            'debt': json['debt'],
            'bedtime': json['bedtime'],
          },
        );
      });
    }
  });
}
