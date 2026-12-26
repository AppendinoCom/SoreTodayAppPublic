import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/apply_day_edit.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/program_resolver.dart';

const updateExercises = [
  Exercise(id: 'squat', name: 'Squat', note: 'Brace.'),
  Exercise(id: 'press', name: 'Bench Press', substitutionIds: ['dip']),
  Exercise(id: 'row', name: 'Row'),
  Exercise(id: 'dip', name: 'Dip'),
];

/// Three weeks of two days. The second week's squat has a RIR of its own.
/// [effort] is the RIR of the two sets of the bench press, [pressReps] its
/// reps: what the new version corrects.
Program twoDayPlan({
  List<int> effort = const [0, 1],
  String pressReps = '8-10',
  String version = '1',
}) => Program.fromJson({
  'id': 'plan',
  'name': 'Plan',
  'version': version,
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        {
          'id': 'd1.press',
          'exercise': 'press',
          'warmups': [
            {'reps': '10'},
          ],
          'sets': [
            for (final rir in effort)
              {'reps': pressReps, 'rir': rir, 'rest': 120},
          ],
          'restNote': '2 min',
        },
        {
          'id': 'd1.row',
          'exercise': 'row',
          'sets': [
            {'reps': '8', 'rir': 1},
          ],
        },
      ],
    },
    {
      'id': 'd2',
      'name': 'Lower',
      'slots': [
        {
          'id': 'd2.squat',
          'exercise': 'squat',
          'sets': [
            {'reps': '5', 'rir': 2},
          ],
        },
      ],
    },
  ],
  'weeks': [
    {'label': 'Block 1'},
    {
      'label': 'Block 1',
      'patches': {
        'd2.squat': {
          'sets': [
            {'reps': '5', 'rir': 1},
          ],
        },
      },
    },
    {'label': 'Block 2'},
  ],
}).withExercises(updateExercises);

/// The day as the lifter's edit of it leaves the program.
Program editDay(
  Program program,
  String dayId,
  Routine Function(Routine day) change, {
  int week = 1,
  EditReach reach = EditReach.everyWeek,
}) => applyDayEdit(
  program: program,
  week: week,
  dayId: dayId,
  draft: change(resolveProgramDay(program, week, dayId)),
  reach: reach,
).program;

Routine editSlot(Routine day, String slotId, Slot Function(Slot slot) change) =>
    day.copyWith(
      slots: [
        for (final slot in day.slots) slot.id == slotId ? change(slot) : slot,
      ],
    );

Slot slotIn(Program program, int week, String dayId, String slotId) =>
    resolveProgramDay(
      program,
      week,
      dayId,
    ).slots.singleWhere((slot) => slot.id == slotId);

/// The RIR of every set of a slot, week by week.
List<List<num?>> effortByWeek(Program program, String dayId, String slotId) => [
  for (var week = 1; week <= program.weeks.length; week++)
    [
      for (final set in slotIn(program, week, dayId, slotId).sets)
        if (set.type == SetType.working) set.rir,
    ],
];
