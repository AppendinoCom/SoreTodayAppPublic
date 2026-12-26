import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/export/csv_columns.dart';
import 'package:soretoday/domain/export/csv_export.dart';
import 'package:soretoday/domain/import/csv_table.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/distance_unit.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'csv_samples.dart';

const header =
    'workout_id,start_time,end_time,duration_seconds,workout_name,program,'
    'program_week,exercise,set_type,set_order,weight,weight_unit,'
    'weight_text,reps,rir,rpe,seconds,distance,distance_unit,rest_seconds,'
    'incline_percent,level,cadence,heart_rate,calories,elevation_m,'
    'pool_length_m,laps,stroke,effort,exercise_notes,readiness';

CsvExportInput _input({
  WeightUnit weightUnit = WeightUnit.kg,
  DistanceUnit distanceUnit = DistanceUnit.km,
}) => CsvExportInput(
  workouts: csvWorkouts,
  exerciseNames: csvNames,
  programs: {'prog': csvProgram},
  notes: csvNotes,
  weightUnit: weightUnit,
  distanceUnit: distanceUnit,
);

void main() {
  group('workouts.csv', () {
    late CsvTable table;
    setUp(() => table = CsvTable.parse(workoutsCsv(_input())!));

    Map<String, String> row(int index) => {
      for (final name in WorkoutColumns.all)
        name: table.cell(table.rows[index], name),
    };

    test('starts with a byte order mark and the documented header', () {
      final text = workoutsCsv(_input())!;
      expect(text, startsWith('﻿$header\r\n'));
      expect(WorkoutColumns.all.join(','), header);
    });

    test('has one row per logged set and none for an empty workout', () {
      expect(table.rows, hasLength(11));
      expect(table.rows.map((r) => table.cell(r, 'workout_id')).toSet(), {
        'w1',
        'w2',
      });
    });

    test('a program day carries its program, week and day name', () {
      final first = row(0);
      expect(first['start_time'], '2026-03-07 18:20:05');
      expect(first['end_time'], '2026-03-07 19:25:05');
      expect(first['duration_seconds'], '3900');
      expect(first['workout_name'], 'Upper A');
      expect(first['program'], 'Upper/Lower');
      expect(first['program_week'], '2');
      expect(row(9)['program'], '');
      expect(row(9)['workout_name'], 'Cardio');
    });

    test('names, notes and kinds of sets come through quoting intact', () {
      expect(row(0)['exercise'], 'Bench Press, "paused"');
      expect(row(0)['set_type'], 'warmup');
      expect(row(4)['set_type'], 'myo_rep');
      expect(row(4)['set_order'], '1');
      expect(row(2)['set_order'], '2');
      expect(row(1)['exercise_notes'], 'Elbows in, "slow" down\nnext time: 85');
      expect(row(5)['exercise_notes'], '');
    });

    test('readiness holds the level of the workout\'s mark, empty without '
        'one', () {
      expect(row(0)['readiness'], '');
      final marked = Workout(
        id: 'w9',
        startedAt: csvStart,
        readiness: const WorkoutReadiness(
          level: ReadinessEase.lighter,
          band: ReadinessBand.low,
          score: 23,
        ),
        exercises: [csvBench],
      );
      final held = Workout(
        id: 'w10',
        startedAt: csvStart.add(const Duration(days: 1)),
        readiness: const WorkoutReadiness(level: ReadinessEase.hold),
        exercises: [csvBench],
      );
      final text = workoutsCsv(
        CsvExportInput(workouts: [marked, held], exerciseNames: csvNames),
      )!;
      final marks = CsvTable.parse(text);
      final levels = {
        for (final r in marks.rows)
          marks.cell(r, 'workout_id'): marks.cell(r, 'readiness'),
      };
      expect(levels, {'w9': 'lighter', 'w10': 'hold'});
    });

    test('effort is written as RIR and as RPE = 10 − RIR', () {
      expect((row(1)['rir'], row(1)['rpe']), ('2', '8'));
      expect((row(2)['rir'], row(2)['rpe']), ('0', '10'));
      expect((row(7)['rir'], row(7)['rpe']), ('1.5', '8.5'));
      expect((row(0)['rir'], row(0)['rpe']), ('', ''));
    });

    test('a load without a weight leaves the weight empty', () {
      final band = row(5);
      expect(band['weight'], '');
      expect(band['weight_unit'], '');
      expect(band['weight_text'], 'Red band');
      expect(row(6)['seconds'], '30');
    });

    test('cardio sets bring time, distance and the watch data', () {
      final run = row(9);
      expect(run['seconds'], '1500');
      expect((run['distance'], run['distance_unit']), ('5', 'km'));
      expect(run['incline_percent'], '1.5');
      expect(run['heart_rate'], '152');
      expect(run['elevation_m'], '42');
      expect(run['effort'], '7');
      final swim = row(10);
      expect(swim['pool_length_m'], '25');
      expect(swim['laps'], '30');
      expect(swim['stroke'], 'freestyle');
    });
  });

  test('weights and distances are in the lifter\'s units', () {
    final table = CsvTable.parse(
      workoutsCsv(
        _input(weightUnit: WeightUnit.lb, distanceUnit: DistanceUnit.mi),
      )!,
    );
    final working = table.rows[1];
    expect(table.cell(working, 'weight'), '181.9');
    expect(table.cell(working, 'weight_unit'), 'lb');
    final run = table.rows[9];
    expect(table.cell(run, 'distance'), '3.106856');
    expect(table.cell(run, 'distance_unit'), 'mi');
  });

  test('body weight and measurements are written in the lifter\'s unit', () {
    final weighIns = [
      WeighIn(id: 'b', day: CalendarDay(2026, 3, 8), kilograms: 80.4),
      WeighIn(id: 'a', day: CalendarDay(2026, 3, 1), kilograms: 81),
    ];
    expect(
      bodyWeightCsv(weighIns, WeightUnit.kg),
      '﻿date,weight,unit\r\n2026-03-01,81,kg\r\n2026-03-08,80.4,kg\r\n',
    );
    expect(
      bodyWeightCsv(weighIns, WeightUnit.lb),
      contains('2026-03-01,178.6,lb'),
    );
    expect(bodyWeightCsv(const [], WeightUnit.kg), isNull);

    final measurements = [
      Measurement(
        id: 'w',
        day: CalendarDay(2026, 3, 1),
        kind: MeasurementKind.waist,
        value: 81.28,
      ),
      Measurement(
        id: 'f',
        day: CalendarDay(2026, 3, 1),
        kind: MeasurementKind.bodyFat,
        value: 15.25,
      ),
    ];
    expect(
      measurementsCsv(measurements, WeightUnit.lb),
      '﻿date,kind,value,unit\r\n'
      '2026-03-01,body_fat,15.3,%\r\n'
      '2026-03-01,waist,32,in\r\n',
    );
    expect(
      measurementsCsv(measurements, WeightUnit.kg),
      contains('2026-03-01,waist,81.3,cm'),
    );
  });

  test('only the files with rows are made', () {
    expect(buildCsvExport(_input()).map((f) => f.name), ['workouts.csv']);
    final none = CsvExportInput(
      workouts: [csvWorkouts.last],
      exerciseNames: const {},
      weighIns: [WeighIn(id: 'a', day: CalendarDay(2026, 3, 1), kilograms: 81)],
    );
    expect(buildCsvExport(none).map((f) => f.name), ['body_weight.csv']);
    expect(
      buildCsvExport(const CsvExportInput(workouts: [], exerciseNames: {})),
      isEmpty,
    );
  });

  test('a long history is written quickly', () {
    final sets = [
      for (var i = 0; i < 20; i++)
        csvSet(SetType.working, i, weight: 100 + i / 4, reps: 8, rir: 2),
    ];
    final workouts = [
      for (var i = 0; i < 2000; i++)
        Workout(
          id: 'w$i',
          startedAt: csvStart.add(Duration(days: i)),
          completedAt: csvStart.add(Duration(days: i, hours: 1)),
          name: 'Workout $i',
          exercises: [WorkoutExercise(exerciseId: 'own.bench', sets: sets)],
        ),
    ];
    final watch = Stopwatch()..start();
    final text = workoutsCsv(
      CsvExportInput(workouts: workouts, exerciseNames: csvNames),
    )!;
    watch.stop();
    expect('\r\n'.allMatches(text).length, 40001);
    // Generous: it takes well under a second on a laptop.
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });
}
