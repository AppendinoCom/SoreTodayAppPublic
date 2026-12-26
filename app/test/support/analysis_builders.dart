import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';

Exercise _ex(
  String id,
  String name,
  List<String> primary, [
  List<String> secondary = const [],
]) => Exercise(
  id: id,
  name: name,
  primaryMuscles: primary,
  secondaryMuscles: secondary,
  equipment: const ['barbell'],
);

/// A small catalogue for analysis tests, one exercise per pattern and
/// muscle, and one the name rules cannot place.
final analysisExercises = {
  for (final exercise in [
    _ex('bench', 'Barbell Bench Press', [Muscle.chest], [Muscle.triceps]),
    _ex('ohp', 'Overhead Press', [Muscle.frontDelts], [Muscle.triceps]),
    _ex('row', 'Barbell Row', [Muscle.midBack, Muscle.lats], [Muscle.biceps]),
    _ex('pulldown', 'Lat Pulldown', [Muscle.lats], [Muscle.biceps]),
    _ex('squat', 'Back Squat', [Muscle.quads], [Muscle.glutes]),
    _ex('rdl', 'Romanian Deadlift', [Muscle.hamstrings], [Muscle.glutes]),
    _ex('legcurl', 'Lying Leg Curl', [Muscle.hamstrings]),
    _ex('curl', 'Barbell Curl', [Muscle.biceps]),
    _ex('pushdown', 'Cable Pushdown', [Muscle.triceps]),
    _ex('lateral', 'Dumbbell Lateral Raise', [Muscle.sideDelts]),
    _ex('reardelt', 'Rear Delt Fly', [Muscle.rearDelts]),
    _ex('calf', 'Standing Calf Raise', [Muscle.calves]),
    _ex('crunch', 'Cable Crunch', [Muscle.abs]),
    _ex('fly', 'Cable Fly', [Muscle.chest]),
    _ex('mystery', 'Zercher Carry Thing', [Muscle.quads]),
  ])
    exercise.id: exercise,
};

/// [count] working sets of [exercise] for [reps], after [warmups] warm-ups.
Slot work(
  String exercise,
  int count, {
  String reps = '8-12',
  num? rir,
  int warmups = 0,
  String? id,
}) => Slot(
  id: id ?? exercise,
  exerciseId: exercise,
  sets: [
    for (var i = 0; i < warmups; i++)
      const PlannedSet(type: SetType.warmup, restSeconds: 60),
    for (var i = 0; i < count; i++)
      PlannedSet.fromJson({'reps': reps, 'rir': ?rir, 'rest': 90}),
  ],
);

Routine day(String id, List<Slot> slots, {String? name}) => Routine(
  id: id,
  name: name ?? id,
  slots: [
    for (final slot in slots)
      Slot.fromJson({...slot.toJson(), 'id': '$id.${slot.id}'}),
  ],
);

/// An upper and lower split on Monday, Tuesday, Thursday and Friday that
/// meets the hypertrophy standard.
List<Routine> balancedDays({num? rir}) => [
  day('upperA', [
    work('bench', 4, rir: rir, warmups: 2),
    work('row', 4, rir: rir),
    work('ohp', 3, rir: rir),
    work('pulldown', 3, rir: rir),
    work('curl', 3, rir: rir),
    work('pushdown', 3, rir: rir),
    work('lateral', 3, rir: rir, reps: '12-15'),
    work('reardelt', 2, rir: rir, reps: '12-15'),
  ], name: 'Upper A'),
  day('lowerA', [
    work('squat', 5, reps: '6-8', rir: rir, warmups: 2),
    work('rdl', 3, rir: rir),
    work('legcurl', 3, rir: rir),
    work('calf', 4, rir: rir, reps: '12-15'),
    work('crunch', 3, rir: rir, reps: '12-15'),
  ], name: 'Lower A'),
  day('upperB', [
    work('bench', 4, reps: '6-8', rir: rir),
    work('pulldown', 4, rir: rir),
    work('fly', 3, rir: rir),
    work('row', 3, rir: rir),
    work('reardelt', 3, rir: rir, reps: '12-15'),
    work('lateral', 3, rir: rir, reps: '12-15'),
  ], name: 'Upper B'),
  day('lowerB', [
    work('squat', 5, rir: rir),
    work('rdl', 3, rir: rir),
    work('legcurl', 3, rir: rir),
    work('calf', 4, rir: rir, reps: '12-15'),
    work('crunch', 3, rir: rir, reps: '12-15'),
  ], name: 'Lower B'),
];

/// The balanced split as a week plan: Monday, Tuesday, Thursday, Friday.
const balancedWeekdays = {1: 'upperA', 2: 'lowerA', 4: 'upperB', 5: 'lowerB'};

WeekPlan get balancedWeekPlan => const WeekPlan(balancedWeekdays);

Map<String, Routine> routinesById(List<Routine> routines) => {
  for (final routine in routines) routine.id: routine,
};

/// Chest every day, nothing for the back or the legs, three hours of it.
List<Routine> faultyDays() => [
  for (final id in ['chest1', 'chest2'])
    day(id, [
      work('bench', 10, reps: '3'),
      work('fly', 10, reps: '3'),
      work('ohp', 8, reps: '3'),
      work('mystery', 2),
    ], name: id == 'chest1' ? 'Chest 1' : 'Chest 2'),
];

/// The balanced split as a program of [weeks] weeks, week [deloadWeek] a
/// deload with half the sets of each slot.
Program balancedProgram({int weeks = 6, int? deloadWeek, num? rir = 2}) {
  final days = balancedDays(rir: rir);
  return Program(
    id: 'balanced',
    name: 'Balanced Upper Lower',
    days: days,
    schedule: const [
      ScheduleEntry(weekday: 1, dayId: 'upperA'),
      ScheduleEntry(weekday: 2, dayId: 'lowerA'),
      ScheduleEntry(weekday: 3),
      ScheduleEntry(weekday: 4, dayId: 'upperB'),
      ScheduleEntry(weekday: 5, dayId: 'lowerB'),
      ScheduleEntry(weekday: 6),
      ScheduleEntry(weekday: 7),
    ],
    weeks: [
      for (var week = 1; week <= weeks; week++)
        week == deloadWeek
            ? ProgramWeek(
                label: 'Deload',
                kind: WeekKind.deload,
                patches: {
                  for (final d in days)
                    for (final slot in d.slots)
                      slot.id: {
                        'sets': [
                          {'x': 2, 'reps': '8-12', 'rir': 4},
                        ],
                      },
                },
              )
            : ProgramWeek(
                label: 'Week $week',
                patches: {
                  for (final d in days)
                    for (final slot in d.slots.take(1))
                      slot.id: {
                        'sets': [
                          {'x': 4, 'reps': '6-8', 'rir': ?rir},
                        ],
                        'note': 'Add a little weight each week.',
                      },
                },
              ),
    ],
  );
}
