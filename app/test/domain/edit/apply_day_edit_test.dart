import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/apply_day_edit.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/run/program_run.dart';

import '../../support/plan_builders.dart';

/// Four weeks. Day `d1` has a press whose sets get harder in week 2 and a
/// note in week 3, a fly, and a dip that is only there in weeks 1 and 2;
/// week 3 trains the fly first and week 4 calls the day something else.
final _program = Program(
  id: 'p',
  name: 'P',
  days: [
    Routine(
      id: 'd1',
      name: 'Push',
      slots: [
        planSlot('press'),
        planSlot('fly', reps: '12-15'),
        planSlot('dip', weeks: [1, 2]),
      ],
    ),
    Routine(id: 'd2', name: 'Pull', slots: [planSlot('row')]),
  ],
  weeks: [
    const ProgramWeek(label: 'Intro'),
    ProgramWeek(
      patches: {
        'press': {
          'sets': [
            {'x': 2, 'reps': '6-8', 'rir': 0, 'rest': 180},
          ],
        },
      },
    ),
    const ProgramWeek(
      label: 'Deload',
      order: {
        'd1': ['fly', 'press'],
      },
      patches: {
        'press': {'note': 'Easy week'},
        'row': {'note': 'Slow'},
      },
    ),
    const ProgramWeek(dayNames: {'d1': 'Push heavy'}),
  ],
);

Routine _shown(
  int week, {
  List<SlotChange> changes = const [],
  int cycle = 1,
}) => ProgramRun(
  program: _program,
  cycle: cycle,
  changes: changes,
).day(week, 'd1');

EditedPlan _save(
  int week,
  EditReach reach,
  Routine Function(Routine day) edit, {
  List<SlotChange> changes = const [],
  int cycle = 1,
}) => applyDayEdit(
  program: _program,
  changes: changes,
  cycle: cycle,
  week: week,
  dayId: 'd1',
  draft: edit(_shown(week, changes: changes, cycle: cycle)),
  reach: reach,
);

List<Map<String, Object?>> _weeks(EditedPlan plan, {int cycle = 1}) =>
    weekViews(plan.program, 'd1', changes: plan.changes, cycle: cycle);

final _before = weekViews(_program, 'd1');

Slot _slot(Routine day, String id) =>
    day.slots.firstWhere((slot) => slot.id == id);

/// Two more working sets for the press.
Routine _fourSets(Routine day) =>
    updateSlot(day, addWorkingSet(addWorkingSet(_slot(day, 'press'))));

void main() {
  test('the note and the effort of the day outlive an edit of it', () {
    final noted = Program(
      id: 'p',
      name: 'P',
      days: [
        _program.days.first
            .withNote('Warm the shoulders up.')
            .withEffort(EffortTracking.off),
      ],
      weeks: _program.weeks,
    );
    final edited = applyDayEdit(
      program: noted,
      week: 2,
      dayId: 'd1',
      draft: _fourSets(resolveProgramDay(noted, 2, 'd1')),
      reach: EditReach.thisWeek,
    ).program.days.single;
    expect(edited.note, 'Warm the shoulders up.');
    expect(edited.effort, EffortTracking.off);
  });

  group('only this week', () {
    test('changed sets show in that week and nowhere else', () {
      final after = _weeks(_save(2, EditReach.thisWeek, _fourSets));
      expect(after[1], dayView(_fourSets(_shown(2))));
      expect(
        [after[0], after[2], after[3]],
        [_before[0], _before[2], _before[3]],
      );
    });

    test('an added exercise exists in that week alone', () {
      final plan = _save(
        3,
        EditReach.thisWeek,
        (day) => addSlot(day, newSlot(id: 'curl', exerciseId: 'curl')),
      );
      final ids = [
        for (var week = 1; week <= 4; week++)
          slotIds(resolveProgramDay(plan.program, week, 'd1')),
      ];
      expect(ids, [
        ['press', 'fly', 'dip'],
        ['press', 'fly', 'dip'],
        ['fly', 'press', 'curl'],
        ['press', 'fly'],
      ]);
    });

    test('a removed exercise is gone from that week alone', () {
      final after = _weeks(
        _save(1, EditReach.thisWeek, (day) => removeSlot(day, 'fly')),
      );
      expect(
        [for (final slot in after[0]['slots']! as List) (slot as Map)['id']],
        ['press', 'dip'],
      );
      expect(after.sublist(1), _before.sublist(1));
    });

    test('a new order and a new name stay in that week', () {
      final after = _weeks(
        _save(
          2,
          EditReach.thisWeek,
          (day) => renameDay(moveSlot(day, 2, 0), 'Push B'),
        ),
      );
      expect(after[1], {
        'name': 'Push B',
        'slots': [
          for (final id in ['dip', 'press', 'fly'])
            (_before[1]['slots']! as List).firstWhere(
              (slot) => (slot as Map)['id'] == id,
            ),
        ],
      });
      expect(
        [after[0], after[2], after[3]],
        [_before[0], _before[2], _before[3]],
      );
    });
  });

  group('from this week on', () {
    test('another exercise takes the slot from that week on', () {
      final plan = _save(
        2,
        EditReach.fromThisWeek,
        (day) => updateSlot(day, withExercise(_slot(day, 'press'), 'bench')),
      );
      final run = ProgramRun(program: plan.program, cycle: 1);
      expect(
        [
          for (var week = 1; week <= 4; week++)
            run
                .day(week, 'd1')
                .slots
                .firstWhere((slot) => slot.id == 'press')
                .exerciseId,
        ],
        ['press', 'bench', 'bench', 'bench'],
      );
      expect(_weeks(plan)[0], _before[0]);
    });

    test('only the field that was edited is written to the later weeks', () {
      // The note is edited in week 2; the sets of week 2 are that week's
      // own and must not spread to weeks 3 and 4.
      final after = _weeks(
        _save(
          2,
          EditReach.fromThisWeek,
          (day) => updateSlot(day, withNote(_slot(day, 'press'), 'Pause')),
        ),
      );
      Map<String, Object?> press(int week) =>
          (after[week - 1]['slots']! as List)
              .cast<Map<String, Object?>>()
              .firstWhere((slot) => slot['id'] == 'press');
      expect(
        [for (var week = 1; week <= 4; week++) press(week)['note']],
        [null, 'Pause', 'Pause', 'Pause'],
      );
      expect((press(2)['sets']! as List).single, containsPair('rir', 0));
      expect((press(3)['sets']! as List).single, containsPair('rir', 1));
    });

    test('an exercise added in week 3 is in weeks 3 and 4', () {
      final plan = _save(
        3,
        EditReach.fromThisWeek,
        (day) => addSlot(day, newSlot(id: 'curl', exerciseId: 'curl'), at: 0),
      );
      final curl = plan.program.days.first.slots.firstWhere(
        (slot) => slot.id == 'curl',
      );
      expect(curl.onlyWeeks, [3, 4]);
      expect(
        [
          for (var week = 1; week <= 4; week++)
            slotIds(resolveProgramDay(plan.program, week, 'd1')),
        ],
        [
          ['press', 'fly', 'dip'],
          ['press', 'fly', 'dip'],
          ['curl', 'fly', 'press'],
          ['curl', 'fly', 'press'],
        ],
      );
    });

    test('an exercise removed in week 2 stays in week 1', () {
      final plan = _save(
        2,
        EditReach.fromThisWeek,
        (day) => removeSlot(day, 'dip'),
      );
      final dip = plan.program.days.first.slots.firstWhere(
        (slot) => slot.id == 'dip',
      );
      expect(dip.onlyWeeks, [1]);
      expect(_weeks(plan)[0], _before[0]);
    });
  });

  group('every week', () {
    test('changed sets replace what every week said about them', () {
      final plan = _save(3, EditReach.everyWeek, _fourSets);
      final sets = [
        for (final week in _weeks(plan))
          ((week['slots']! as List).cast<Map<String, Object?>>().firstWhere(
                (slot) => slot['id'] == 'press',
              )['sets']!
              as List),
      ];
      expect(sets, everyElement(sets.first));
      expect(sets.first.single, {
        'x': 4,
        'reps': '8-10',
        'rir': 1,
        'rest': 120,
      });
      // Written into the base day: no week patches the sets any more.
      expect(
        plan.program.weeks.every(
          (week) => !(week.patches['press']?.containsKey('sets') ?? false),
        ),
        isTrue,
      );
      // What the weeks say about other fields is still there.
      expect(plan.program.weeks[2].patches['press'], {'note': 'Easy week'});
    });

    test('a new name and order go into the base day', () {
      final plan = _save(
        1,
        EditReach.everyWeek,
        (day) => renameDay(moveSlot(day, 1, 0), 'Chest'),
      );
      expect(plan.program.days.first.name, 'Chest');
      expect(slotIds(plan.program.days.first), ['fly', 'press', 'dip']);
      expect(plan.program.weeks.every((week) => week.dayNames.isEmpty), isTrue);
      expect(plan.program.weeks.every((week) => week.order.isEmpty), isTrue);
    });

    test('a removed exercise is gone with everything said about it', () {
      final plan = _save(
        2,
        EditReach.everyWeek,
        (day) => removeSlot(day, 'press'),
      );
      expect(slotIds(plan.program.days.first), ['fly', 'dip']);
      expect(
        plan.program.weeks.any((week) => week.patches.containsKey('press')),
        isFalse,
      );
    });

    test('an exercise that is only in some weeks is not spread to all', () {
      final plan = _save(
        1,
        EditReach.everyWeek,
        (day) => updateSlot(day, withNote(_slot(day, 'dip'), 'Lean in')),
      );
      final dip = plan.program.days.first.slots.last;
      expect(dip.note, 'Lean in');
      expect(dip.onlyWeeks, [1, 2]);
    });
  });

  test('other days and what weeks say about them are left alone', () {
    final plan = _save(3, EditReach.everyWeek, (day) => removeSlot(day, 'fly'));
    expect(weekViews(plan.program, 'd2'), weekViews(_program, 'd2'));
    expect(plan.program.weeks[2].patches['row'], {'note': 'Slow'});
    expect(plan.program.weeks[0].label, 'Intro');
  });

  test('a slot keeps its id through every kind of edit', () {
    final plan = _save(
      2,
      EditReach.fromThisWeek,
      (day) => moveSlot(
        updateSlot(
          _fourSets(day),
          withExercise(_slot(day, 'fly'), 'cable-fly'),
        ),
        0,
        2,
      ),
    );
    expect(slotIds(ProgramRun(program: plan.program, cycle: 1).day(2, 'd1')), [
      'fly',
      'dip',
      'press',
    ]);
  });

  test('saving a day that was not changed changes nothing', () {
    for (final reach in EditReach.values) {
      final plan = _save(3, reach, (day) => day);
      expect(plan.program.toJson(), _program.toJson(), reason: '$reach');
    }
  });

  group('a program without weeks', () {
    final plain = Program(
      id: 'q',
      name: 'Q',
      days: [
        Routine(
          id: 'd1',
          name: 'A',
          slots: [planSlot('press'), planSlot('fly')],
        ),
      ],
    );

    test('takes the edit into its days and gets no week layer', () {
      final day = resolveProgramDay(plain, 1, 'd1');
      final plan = applyDayEdit(
        program: plain,
        week: 1,
        dayId: 'd1',
        draft: renameDay(removeSlot(_fourSets(day), 'fly'), 'Upper'),
        reach: EditReach.thisWeek,
      );
      expect(plan.program.weeks, isEmpty);
      expect(plan.program.days.single.name, 'Upper');
      expect(slotIds(plan.program.days.single), ['press']);
      expect(plan.program.days.single.slots.single.onlyWeeks, isNull);
      expect(plan.program.days.single.slots.single.sets, hasLength(5));
    });
  });

  group('a new cycle', () {
    test('replays the weeks as the editor left them', () {
      final plan = _save(
        2,
        EditReach.fromThisWeek,
        (day) => updateSlot(day, withExercise(_slot(day, 'press'), 'bench')),
        cycle: 3,
      );
      expect(_weeks(plan, cycle: 4), _weeks(plan, cycle: 3));
      expect(_weeks(plan, cycle: 4)[0], _before[0]);
    });
  });

  group('a swap made during a workout', () {
    // From cycle 2, week 2 on the lifter does dips with their own sets
    // in the slot of the press.
    const swap = SlotChange(
      slotId: 'press',
      cycle: 2,
      weekNumber: 2,
      dayId: 'd1',
      patch: {
        'exercise': 'machine-press',
        'note': null,
        'sets': [
          {'x': 3, 'reps': '10-12', 'rest': 90},
        ],
      },
    );

    List<Object?> exercises(List<Map<String, Object?>> weeks) => [
      for (final week in weeks)
        (week['slots']! as List).cast<Map<String, Object?>>().firstWhere(
          (slot) => slot['id'] == 'press',
        )['exercise'],
    ];

    test('stays in force when the editor changes something else', () {
      final plan = _save(
        3,
        EditReach.everyWeek,
        (day) => updateSlot(day, withRestNote(_slot(day, 'fly'), '2 min')),
        changes: [swap],
        cycle: 2,
      );
      expect(plan.changes.single.patch, swap.patch);
      expect(exercises(_weeks(plan, cycle: 2)), [
        'press',
        'machine-press',
        'machine-press',
        'machine-press',
      ]);
    });

    test('gives way to the editor in the weeks of the reach only', () {
      final plan = _save(
        3,
        EditReach.thisWeek,
        (day) => updateSlot(day, withExercise(_slot(day, 'press'), 'bench')),
        changes: [swap],
        cycle: 2,
      );
      // Week 3 trains the fly first, so the press is the second slot.
      expect(exercises(_weeks(plan, cycle: 2)), [
        'press',
        'machine-press',
        'bench',
        'machine-press',
      ]);
      // The swap let go of the exercise and kept the rest.
      expect(plan.changes.single.patch!.keys, ['note', 'sets']);
      final week3 = ProgramRun(
        program: plan.program,
        cycle: 2,
        changes: plan.changes,
      ).day(3, 'd1').slots[1];
      expect(SlotSets.of(week3).working, hasLength(3));
    });

    test('weeks outside the reach read exactly as before', () {
      final before = weekViews(_program, 'd1', changes: [swap], cycle: 2);
      final plan = _save(
        3,
        EditReach.fromThisWeek,
        (day) => updateSlot(
          day,
          withExercise(_slot(_fourSets(day), 'press'), 'bench'),
        ),
        changes: [swap],
        cycle: 2,
      );
      final after = _weeks(plan, cycle: 2);
      expect(after.sublist(0, 2), before.sublist(0, 2));
      expect(exercises(after), ['press', 'machine-press', 'bench', 'bench']);
    });

    test('once edited, the next cycle replays what the weeks show now', () {
      final plan = _save(
        3,
        EditReach.fromThisWeek,
        (day) => updateSlot(day, withExercise(_slot(day, 'press'), 'bench')),
        changes: [swap],
        cycle: 2,
      );
      expect(
        exercises(_weeks(plan, cycle: 3)),
        exercises(_weeks(plan, cycle: 2)),
      );
    });

    test('goes with its slot when the slot is taken out for good', () {
      final plan = _save(
        2,
        EditReach.everyWeek,
        (day) => removeSlot(day, 'press'),
        changes: [swap],
        cycle: 2,
      );
      expect(plan.changes, isEmpty);
    });
  });
}
