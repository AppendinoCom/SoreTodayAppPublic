import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/program_edit.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/plan/update/program_merge.dart';
import 'package:soretoday/domain/plan/update/update_selection.dart';
import 'package:soretoday/domain/program_resolver.dart';

import 'update_fixture.dart';

void main() {
  final base = twoDayPlan();
  final theirs = twoDayPlan(effort: [1, 0], pressReps: '6-8', version: '2');

  Program merged(Program mine) =>
      mergeProgram(mine: mine, base: base, theirs: theirs)!;

  test('an edit of one exercise keeps the correction of another', () {
    final mine = editDay(
      base,
      'd1',
      (day) => editSlot(day, 'd1.row', (slot) => setRirOfAll(slot, 3)),
    );
    final result = merged(mine);
    expect(result.version, '2');
    expect(effortByWeek(result, 'd1', 'd1.row'), [
      for (var week = 1; week <= 3; week++) [3],
    ]);
    expect(effortByWeek(result, 'd1', 'd1.press'), [
      for (var week = 1; week <= 3; week++) [1, 0],
    ]);
  });

  test('of one exercise only what the lifter changed stays', () {
    // The reps of one week are the lifter's; the RIR there is still the
    // new version's, and so are the reps of the other weeks.
    final mine = editDay(
      base,
      'd1',
      (day) => editSlot(
        day,
        'd1.press',
        (slot) => withSets(
          slot,
          working: [
            for (final set in SlotSets.of(slot).working) withReps(set, '12'),
          ],
        ),
      ),
      week: 2,
      reach: EditReach.thisWeek,
    );
    final result = merged(mine);
    List<String?> reps(int week) => [
      for (final set in SlotSets.of(
        slotIn(result, week, 'd1', 'd1.press'),
      ).working)
        set.reps?.label,
    ];
    expect(reps(1), ['6-8', '6-8']);
    expect(reps(2), ['12', '12']);
    expect(reps(3), ['6-8', '6-8']);
    expect(effortByWeek(result, 'd1', 'd1.press'), [
      for (var week = 1; week <= 3; week++) [1, 0],
    ]);
  });

  test('a value both changed is the lifter\'s', () {
    final mine = editDay(
      base,
      'd1',
      (day) => editSlot(day, 'd1.press', (slot) => setRirOfAll(slot, 2)),
    );
    expect(effortByWeek(merged(mine), 'd1', 'd1.press').first, [2, 2]);
  });

  test('sets the lifter added or took out are theirs as they stand', () {
    final mine = editDay(
      base,
      'd1',
      (day) => editSlot(day, 'd1.press', addWorkingSet),
    );
    expect(effortByWeek(merged(mine), 'd1', 'd1.press').first, [0, 1, 1]);
  });

  test('another exercise in a slot stays, without words about the old one', () {
    final mine = editDay(
      base,
      'd1',
      (day) => editSlot(day, 'd1.press', (slot) => withExercise(slot, 'dip')),
    );
    final noted = editDay(
      theirs,
      'd1',
      (day) => editSlot(
        day,
        'd1.press',
        (slot) => withNote(slot, 'Pause on the chest.'),
      ),
    );
    final result = mergeProgram(mine: mine, base: base, theirs: noted)!;
    final slot = slotIn(result, 1, 'd1', 'd1.press');
    expect(slot.exerciseId, 'dip');
    expect(slot.note, isNull);
    // The effort of the slot is still corrected.
    expect(effortByWeek(result, 'd1', 'd1.press').first, [1, 0]);
  });

  test('exercises added, taken out and moved stay so', () {
    final mine = editDay(
      base,
      'd1',
      (day) => day.copyWith(
        slots: [
          newSlot(id: 'mine', exerciseId: 'dip'),
          for (final slot in day.slots)
            if (slot.id != 'd1.row') slot,
        ],
      ),
    );
    final day = merged(mine).days.first;
    expect([for (final slot in day.slots) slot.id], ['mine', 'd1.press']);
    expect(effortByWeek(merged(mine), 'd1', 'd1.press').first, [1, 0]);
  });

  test('days added, taken out, moved and renamed stay so', () {
    var mine = addDay(removeDay(base, 'd2'), id: 'arms', name: 'Arms');
    mine = editDay(
      mine,
      'arms',
      (day) => day.copyWith(
        slots: [newSlot(id: 'curl', exerciseId: 'row')],
      ),
      week: 2,
      reach: EditReach.thisWeek,
    );
    mine = moveDay(mine, 1, 0);
    mine = editDay(mine, 'd1', (day) => day.copyWith(name: 'Push'));
    final result = merged(mine);
    expect(
      [for (final day in result.days) (day.id, day.name)],
      [('arms', 'Arms'), ('d1', 'Push')],
    );
    expect(result.days.first.slots.single.onlyWeeks, [2]);
    expect(effortByWeek(result, 'd1', 'd1.press').first, [1, 0]);
  });

  test('the rule and the note of an edited day stay', () {
    final noted = Program.fromJson({
      ...base.toJson(),
      'days': [
        for (final day in base.days)
          (day.id == 'd1' ? day.withNote('Warm the shoulders up.') : day)
              .toJson(),
      ],
    });
    final mine = editDay(noted, 'd1', (day) => day.copyWith(name: 'Push'));
    expect(merged(mine).days.first.note, 'Warm the shoulders up.');
  });

  test('names, blocks, the kind of a week and the schedule merge, too', () {
    var mine = renameProgram(base, 'My plan');
    mine = describeWeeks(mine, {3}, label: 'Peak');
    mine = withWeekKind(mine, 2, WeekKind.deload);
    mine = withDefaultSchedule(mine);
    final renamed = describeWeeks(theirs, {1}, label: 'Intro Week');
    final result = mergeProgram(mine: mine, base: base, theirs: renamed)!;
    expect(result.name, 'My plan');
    expect(
      [for (final week in result.weeks) week.label],
      ['Intro Week', 'Block 1', 'Peak'],
    );
    expect(result.weeks[1].kind, WeekKind.deload);
    expect(result.schedule, hasLength(7));
  });

  test('a copy with nothing changed reads as the new version', () {
    expect(merged(base).withExercises(const []).toJson(), {
      ...theirs.withExercises(const []).toJson(),
    });
  });

  test('weeks added or taken out leave the choice to the lifter', () {
    for (final mine in [addWeek(base), removeWeek(base, 3)]) {
      expect(mergeProgram(mine: mine, base: base, theirs: theirs), isNull);
    }
  });

  test('so does a new version with other days', () {
    final mine = renameProgram(base, 'My plan');
    for (final fresh in [removeDay(theirs, 'd2'), addWeek(theirs)]) {
      expect(mergeProgram(mine: mine, base: base, theirs: fresh), isNull);
    }
  });

  group('exercises only one of them has', () {
    Program withSlots(Program program, List<String> ids, {int? week}) =>
        editDay(
          program,
          'd1',
          (day) => day.copyWith(
            slots: [
              ...day.slots,
              for (final id in ids) newSlot(id: id, exerciseId: 'dip'),
            ],
          ),
          week: week ?? 1,
          reach: week == null ? EditReach.everyWeek : EditReach.thisWeek,
        );
    Program without(Program program, String id, {int? week}) => editDay(
      program,
      'd1',
      (day) => day.copyWith(
        slots: [
          for (final slot in day.slots)
            if (slot.id != id) slot,
        ],
      ),
      week: week ?? 1,
      reach: week == null ? EditReach.everyWeek : EditReach.thisWeek,
    );
    List<String> slotsIn(Program program, int week) => [
      for (final slot in resolveProgramDay(program, week, 'd1').slots) slot.id,
    ];

    // The file the program came from already had the lifter's abs in it.
    final cameWithAbs = withSlots(base, ['abs']);

    test('one the program came in with stays, and the rest is corrected', () {
      for (final mine in [cameWithAbs, renameProgram(cameWithAbs, 'Mine')]) {
        final result = mergeProgram(
          mine: mine,
          base: cameWithAbs,
          theirs: theirs,
        )!;
        expect(slotsIn(result, 2), ['d1.press', 'd1.row', 'abs']);
        expect(effortByWeek(result, 'd1', 'd1.press').first, [1, 0]);
      }
    });

    test('one the lifter took out of it does not come back', () {
      final result = mergeProgram(
        mine: withSlots(without(cameWithAbs, 'abs'), ['curl']),
        base: cameWithAbs,
        theirs: theirs,
      )!;
      expect(slotsIn(result, 1), ['d1.press', 'd1.row', 'curl']);
    });

    test('one the new version adds comes in where it has it', () {
      final fresh = editDay(
        theirs,
        'd1',
        (day) => day.copyWith(
          slots: [
            day.slots.first,
            newSlot(id: 'd1.fly', exerciseId: 'dip'),
            ...day.slots.skip(1),
          ],
        ),
      );
      final result = mergeProgram(
        mine: withSlots(base, ['abs']),
        base: base,
        theirs: fresh,
      )!;
      expect(slotsIn(result, 1), ['d1.press', 'd1.fly', 'd1.row', 'abs']);
      // Also where the lifter has an order of their own.
      final moved = editDay(
        base,
        'd1',
        (day) => day.copyWith(slots: day.slots.reversed.toList()),
      );
      expect(
        slotsIn(mergeProgram(mine: moved, base: base, theirs: fresh)!, 1),
        ['d1.row', 'd1.press', 'd1.fly'],
      );
    });

    test('it never comes between two exercises of a superset', () {
      final fresh = withSlots(theirs, ['d1.fly']);
      final mine = editDay(
        base,
        'd1',
        (day) => groupWithNext(
          day.copyWith(
            slots: [
              day.slots.last,
              newSlot(id: 'abs', exerciseId: 'dip'),
              day.slots.first,
            ],
          ),
          'd1.row',
        ),
      );
      final result = mergeProgram(mine: mine, base: base, theirs: fresh)!;
      // The new version has the fly behind the row.
      expect(slotsIn(result, 1), ['d1.row', 'abs', 'd1.fly', 'd1.press']);
    });

    test('a week the new version leaves an exercise out of loses it', () {
      final fresh = without(theirs, 'd1.row', week: 2);
      final mine = withSlots(base, ['abs']);
      final result = mergeProgram(mine: mine, base: base, theirs: fresh)!;
      expect(slotsIn(result, 1), ['d1.press', 'd1.row', 'abs']);
      expect(slotsIn(result, 2), ['d1.press', 'abs']);
    });

    test('one the program itself had goes, unless it is left', () {
      final fresh = without(theirs, 'd1.row');
      Program updated({Set<String> left = const {}}) => mergeProgram(
        mine: withSlots(base, ['abs']),
        base: base,
        theirs: fresh,
        dropped: const {'d1.row'},
        selection: UpdateSelection(left: left),
      )!;
      expect(slotsIn(updated(), 1), ['d1.press', 'abs']);
      expect(slotsIn(updated(left: {'d1.row'}), 1), [
        'd1.press',
        'd1.row',
        'abs',
      ]);
    });

    test('the lifter chooses what comes and what goes', () {
      final fresh = withSlots(theirs, ['d1.fly']);
      final result = mergeProgram(
        mine: withSlots(cameWithAbs, ['curl']),
        base: cameWithAbs,
        theirs: fresh,
        selection: const UpdateSelection(
          left: {'d1.press', 'd1.fly'},
          removed: {'abs'},
        ),
      )!;
      expect(slotsIn(result, 1), ['d1.press', 'd1.row', 'curl']);
      expect(effortByWeek(result, 'd1', 'd1.press').first, [0, 1]);
      // A plan nobody edited takes the choice as well.
      final plain = mergeProgram(
        mine: base,
        base: base,
        theirs: fresh,
        selection: const UpdateSelection(left: {'d1.press'}),
      )!;
      expect(slotsIn(plain, 1), ['d1.press', 'd1.row', 'd1.fly']);
      expect(effortByWeek(plain, 'd1', 'd1.press').first, [0, 1]);
    });
  });
}
