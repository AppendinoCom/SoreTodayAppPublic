import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/plan_problems.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/domain/plan/edit/program_factory.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../../support/plan_builders.dart';

final _program = Program(
  id: 'p',
  name: 'P',
  shortDescription: 'Short',
  days: [
    Routine(
      id: 'd1',
      name: 'Push',
      slots: [
        planSlot('press'),
        planSlot('dip', weeks: [2]),
        planSlot('fly', weeks: [1, 3]),
      ],
    ),
    const Routine(id: 'rest', name: 'Rest'),
    Routine(id: 'd2', name: 'Pull', slots: [planSlot('row')]),
  ],
  weeks: const [
    ProgramWeek(label: 'Block 1'),
    ProgramWeek(
      label: 'Block 1',
      note: 'Push it',
      dayNames: {'d1': 'Push heavy'},
      order: {
        'd1': ['dip', 'press'],
      },
      patches: {
        'press': {'note': 'Heavy'},
        'row': {'note': 'Strict'},
      },
    ),
    ProgramWeek(label: 'Deload'),
  ],
  schedule: const [
    ScheduleEntry(weekday: 1, dayId: 'd1'),
    ScheduleEntry(weekday: 2),
    ScheduleEntry(weekday: 3, dayId: 'd2'),
  ],
);

List<List<String>> _slotsByWeek(Program program, String dayId) => [
  for (var week = 1; week <= program.weeks.length; week++)
    slotIds(resolveProgramDay(program, week, dayId)),
];

String Function() _ids(String prefix) {
  var next = 0;
  return () => '$prefix${++next}';
}

void main() {
  group('the program itself', () {
    test('is renamed and described, and an empty description is none', () {
      final edited = describeProgram(
        renameProgram(_program, ' Mine '),
        shortDescription: '  ',
        description: 'Long text',
      );
      expect(
        (edited.name, edited.shortDescription, edited.description),
        ('Mine', null, 'Long text'),
      );
      expect(edited.days, same(_program.days));
    });
  });

  group('days', () {
    test('a new day goes to the end as a rest day', () {
      final added = addDay(_program, id: 'd3', name: 'Legs');
      expect(
        [for (final day in added.days) day.id],
        ['d1', 'rest', 'd2', 'd3'],
      );
      expect(added.days.last.isRest, isTrue);
    });

    test('days are reordered', () {
      expect(
        [for (final day in moveDay(_program, 2, 0).days) day.id],
        ['d2', 'd1', 'rest'],
      );
    });

    test('a removed day takes along what the weeks and the schedule say', () {
      final removed = removeDay(_program, 'd1');
      expect([for (final day in removed.days) day.id], ['rest', 'd2']);
      final week = removed.weeks[1];
      expect(week.dayNames, isEmpty);
      expect(week.order, isEmpty);
      expect(week.patches.keys, ['row']);
      expect(
        [for (final entry in removed.schedule) entry.dayId],
        [null, null, 'd2'],
      );
      expect(problemsOfProgram(removed), isEmpty);
    });

    test('a copy of a day reads the same in every week under new ids', () {
      final copied = duplicateDay(
        _program,
        'd1',
        id: 'd1b',
        name: 'Push B',
        newSlotId: _ids('s'),
      );
      expect(
        [for (final day in copied.days) day.id],
        ['d1', 'd1b', 'rest', 'd2'],
      );
      expect(_slotsByWeek(copied, 'd1b'), [
        ['s1', 's3'],
        ['s2', 's1'],
        ['s1', 's3'],
      ]);
      for (var week = 1; week <= 3; week++) {
        final source = resolveProgramDay(copied, week, 'd1');
        final copy = resolveProgramDay(copied, week, 'd1b');
        expect(
          [for (final slot in copy.slots) slotView(slot)..remove('id')],
          [for (final slot in source.slots) slotView(slot)..remove('id')],
        );
      }
      expect(problemsOfProgram(copied), isEmpty);
    });
  });

  group('weeks', () {
    test('a program without weeks gets a week layer once', () {
      final plain = Program(id: 'q', name: 'Q', days: _program.days);
      final layered = addWeekLayer(plain, 4);
      expect(layered.weeks, hasLength(4));
      expect(addWeekLayer(layered, 2).weeks, hasLength(4));
    });

    test('a week added at the end follows the base days', () {
      final added = addWeek(_program);
      expect(added.weeks, hasLength(4));
      expect(_slotsByWeek(added, 'd1').last, ['press']);
    });

    test('a copied week sits after its source and reads the same', () {
      final copied = duplicateWeek(_program, 2);
      expect(
        [for (final week in copied.weeks) week.label],
        ['Block 1', 'Block 1', 'Block 1', 'Deload'],
      );
      expect(_slotsByWeek(copied, 'd1'), [
        ['press', 'fly'],
        ['dip', 'press'],
        ['dip', 'press'],
        ['press', 'fly'],
      ]);
      expect(resolveProgramDay(copied, 3, 'd1').name, 'Push heavy');
    });

    test('a removed week moves the later ones down', () {
      final removed = removeWeek(_program, 1);
      expect(
        [for (final week in removed.weeks) week.label],
        ['Block 1', 'Deload'],
      );
      expect(_slotsByWeek(removed, 'd1'), [
        ['dip', 'press'],
        ['press', 'fly'],
      ]);
    });

    test('a slot that was only in the removed week goes with it', () {
      final removed = removeWeek(_program, 2);
      expect(slotIds(removed.days.first), ['press', 'fly']);
      // The fly is in both weeks that are left: it is listed for none.
      expect(removed.days.first.slots.last.onlyWeeks, isNull);
      expect(problemsOfProgram(removed), isEmpty);
    });

    test('a week out of range is not copied or removed', () {
      expect(duplicateWeek(_program, 4), same(_program));
      expect(removeWeek(_program, 0), same(_program));
    });

    test('a single week is folded into plain days', () {
      final oneWeek = removeWeek(removeWeek(_program, 3), 1);
      final plain = flattenWeeks(oneWeek);
      expect(plain.weeks, isEmpty);
      expect(plain.days.first.name, 'Push heavy');
      expect(slotIds(plain.days.first), ['dip', 'press']);
      expect(plain.days.first.slots.last.note, 'Heavy');
      expect(plain.days.first.slots.every((s) => s.onlyWeeks == null), isTrue);
      expect(flattenWeeks(_program), same(_program));
    });

    test('a day folded out of its week keeps its note', () {
      final noted = Program(
        id: 'p',
        name: 'P',
        days: [
          Routine(id: 'd1', name: 'Push', note: 'Belt', slots: [planSlot('a')]),
          const Routine(id: 'rest', name: 'Rest'),
        ],
        weeks: const [ProgramWeek()],
      );
      final plain = flattenWeeks(noted);
      expect([for (final day in plain.days) day.note], ['Belt', null]);
    });

    test('a week and a whole block are renamed', () {
      expect(weeksOfBlock(_program, 1), {1, 2});
      expect(weeksOfBlock(_program, 3), {3});
      final renamed = describeWeeks(_program, {1, 2}, label: 'Base');
      expect(
        [for (final week in renamed.weeks) week.label],
        ['Base', 'Base', 'Deload'],
      );
      // The note was not named, so it stays.
      expect(renamed.weeks[1].note, 'Push it');
      final cleared = describeWeeks(_program, {2}, label: ' ', note: '');
      expect((cleared.weeks[1].label, cleared.weeks[1].note), (null, null));
    });
  });

  group('schedule', () {
    test('a default schedule spreads the training days over a week', () {
      final scheduled = withDefaultSchedule(withoutSchedule(_program));
      expect(
        [for (final entry in scheduled.schedule) entry.weekday],
        [1, 2, 3, 4, 5, 6, 7],
      );
      expect(
        [for (final entry in scheduled.schedule) entry.dayId],
        ['d1', null, null, 'd2', null, null, null],
      );
    });

    test('a weekday gets another day or a rest', () {
      final edited = scheduleDay(scheduleDay(_program, 1, 'd2'), 0, null);
      expect(
        [for (final entry in edited.schedule) entry.dayId],
        [null, 'd2', 'd2'],
      );
      expect(withoutSchedule(_program).schedule, isEmpty);
    });
  });

  group('swaps', () {
    const swaps = [
      SlotChange(slotId: 'press', cycle: 2, weekNumber: 2, dayId: 'd1'),
      SlotChange(slotId: 'row', cycle: 2, weekNumber: 3, dayId: 'd2'),
      SlotChange(slotId: 'row', cycle: 1, weekNumber: 3, dayId: 'd2'),
    ];

    test('those of a removed day go with it', () {
      final left = swapsStillInPlan(removeDay(_program, 'd2'), swaps);
      expect([for (final swap in left) swap.slotId], ['press']);
    });

    test('those behind a week put in or taken out move with their week', () {
      List<int> weeks(List<SlotChange> changes) => [
        for (final change in changes) change.weekNumber,
      ];
      expect(weeks(shiftSwaps(swaps, cycle: 2, fromWeek: 3, by: 1)), [2, 4, 3]);
      expect(weeks(shiftSwaps(swaps, cycle: 2, fromWeek: 2, by: -1)), [
        1,
        2,
        3,
      ]);
    });
  });

  group('new programs', () {
    test('one made from nothing has days and no weeks unless asked', () {
      const days = [Routine(id: 'a', name: 'A'), Routine(id: 'b', name: 'B')];
      final plain = newProgram(id: 'own.1', name: ' Mine ', days: days);
      expect((plain.name, plain.days.length), ('Mine', 2));
      expect(plain.weeks, isEmpty);
      expect(
        newProgram(id: 'x', name: 'X', days: days, weekCount: 6).weeks,
        hasLength(6),
      );
      expect(problemsOfProgram(plain), isEmpty);
    });

    test('a duplicate is the same plan under another id and name', () {
      final copy = duplicateProgram(_program, id: 'own.2', name: 'P copy');
      expect((copy.id, copy.name), ('own.2', 'P copy'));
      expect(
        copy.toJson()
          ..remove('id')
          ..remove('name'),
        _program.toJson()
          ..remove('id')
          ..remove('name'),
      );
    });
  });

  group('problems', () {
    test('a sound program has none', () {
      expect(problemsOfProgram(_program), isEmpty);
    });

    test('empty names are found, in the weeks too', () {
      expect(problemsOfProgram(renameProgram(_program, ' ')), [
        PlanProblem.programNameMissing,
      ]);
      expect(problemsOfDay(const Routine(id: 'd', name: ' ')), [
        PlanProblem.dayNameMissing,
      ]);
      final blankWeekName = Program(
        id: 'p',
        name: 'P',
        days: _program.days,
        weeks: const [
          ProgramWeek(dayNames: {'d1': ''}),
        ],
      );
      expect(problemsOfProgram(blankWeekName), [PlanProblem.dayNameMissing]);
    });

    test('duplicate ids, no days and an unknown scheduled day are found', () {
      final slot = planSlot('same');
      expect(
        problemsOfProgram(
          Program(
            id: 'p',
            name: 'P',
            days: [
              Routine(id: 'd', name: 'A', slots: [slot]),
              Routine(id: 'd', name: 'B', slots: [slot]),
            ],
            schedule: const [ScheduleEntry(weekday: 1, dayId: 'gone')],
          ),
        ),
        [
          PlanProblem.duplicateDayId,
          PlanProblem.duplicateSlotId,
          PlanProblem.scheduleDayUnknown,
        ],
      );
      expect(problemsOfProgram(const Program(id: 'p', name: 'P')), [
        PlanProblem.noDays,
      ]);
      expect(problemsOfDay(Routine(id: 'd', name: 'A', slots: [slot, slot])), [
        PlanProblem.duplicateSlotId,
      ]);
    });
  });
}
