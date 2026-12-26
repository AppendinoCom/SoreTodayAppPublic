import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/run/run_progress.dart';
import 'package:soretoday/domain/run/skipped_day.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

/// Monday 7 December 2026, the day every run here begins on.
final firstMonday = CalendarDay(2026, 12, 7);

Map<String, Object?> _day(String id, String name, {List<int>? weeks}) => {
  'id': id,
  'name': name,
  'slots': [
    {
      'id': '$id.lift',
      'exercise': 'lift',
      'weeks': ?weeks,
      'sets': [
        {'reps': '5', 'rir': 2},
        {'reps': '5', 'rir': 2},
      ],
    },
  ],
};

Map<String, Object?> _on(int weekday, [String? day]) => {
  'weekday': weekday,
  'day': ?day,
};

/// Four weeks of five and six days by turns, like Powerbuilding: Monday to
/// Friday, and Saturday in the even weeks. The cycle has a day of rest.
final alternatingProgram = Program.fromJson({
  'id': 'alternating',
  'name': 'Alternating',
  'exercises': [
    {
      'id': 'lift',
      'name': 'Lift',
      'primary': ['quads'],
    },
  ],
  'days': [
    for (final (index, name) in [
      'Squat',
      'Bench',
      'Legs',
      'Push',
      'Pull',
    ].indexed)
      _day('d${index + 1}', 'Day ${index + 1}: $name'),
    _day('d6', 'Day 6: Arms', weeks: [2, 4]),
    {'id': 'd7', 'name': 'Day 7: Rest', 'slots': <Object?>[]},
  ],
  'weeks': [
    for (var week = 1; week <= 4; week++) {'label': 'Block 1'},
  ],
  'schedule': [for (var day = 1; day <= 6; day++) _on(day, 'd$day'), _on(7)],
});

/// Two weeks of four days and two of two, like Squat: Monday, Tuesday,
/// Thursday and Friday, then Monday and Thursday.
final shrinkingProgram = Program.fromJson({
  'id': 'shrinking',
  'name': 'Shrinking',
  'exercises': [
    {
      'id': 'lift',
      'name': 'Lift',
      'primary': ['quads'],
    },
  ],
  'days': [
    _day('d1', 'Day 1: Squat'),
    _day('d2', 'Day 2: Bench', weeks: [1, 2]),
    _day('d3', 'Day 3: Deadlift'),
    _day('d4', 'Day 4: Upper', weeks: [1, 2]),
  ],
  'weeks': [for (var week = 1; week <= 4; week++) <String, Object?>{}],
  'schedule': [
    _on(1, 'd1'),
    _on(2, 'd2'),
    _on(3),
    _on(4, 'd3'),
    _on(5, 'd4'),
    _on(6),
    _on(7),
  ],
});

/// A finished workout of day [dayId] of [week], trained on [day].
Workout trained(Program program, int week, String dayId, CalendarDay day) =>
    Workout(
      id: '$week-$dayId',
      startedAt: day.at(17, 0),
      completedAt: day.at(18, 0),
      position: ProgramPosition(
        programId: program.id,
        cycle: 1,
        weekNumber: week,
        dayId: dayId,
      ),
    );

/// The run of [program] with [done] trained: `(week, day, on)`, `on` in
/// days from [firstMonday].
RunProgress runOf(
  Program program,
  List<(int, String, int)> done, {
  List<(int, String)> skipped = const [],
}) => RunProgress(
  ProgramRun(
    program: program,
    cycle: 1,
    skipped: [
      for (final (week, dayId) in skipped)
        SkippedDay(
          cycle: 1,
          weekNumber: week,
          dayId: dayId,
          skippedAt: firstMonday.at(12, 0),
        ),
    ],
  ),
  [
    for (final (week, dayId, on) in done)
      trained(program, week, dayId, firstMonday.addDays(on)),
  ],
);

/// Every day of [week] of [alternatingProgram] on its weekday.
List<(int, String, int)> alternatingWeek(int week) => [
  for (var day = 1; day <= (week.isEven ? 6 : 5); day++)
    (week, 'd$day', (week - 1) * 7 + day - 1),
];
