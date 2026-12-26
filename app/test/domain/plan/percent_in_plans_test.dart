import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/plan_file.dart';
import 'package:soretoday/domain/generator/slot_edits.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/percent_target.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/plan/slot_summary.dart';
import 'package:soretoday/domain/plan/update/pinned_defaults.dart';
import 'package:soretoday/domain/plan/update/program_changes.dart';
import 'package:soretoday/domain/plan/update/program_merge.dart';
import 'package:soretoday/domain/plan/update/run_plan.dart';
import 'package:soretoday/domain/plan/without_effort.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/run/program_run.dart';
import 'package:soretoday/domain/workout_sheet/exercise_swap.dart';

import 'update/update_fixture.dart';

/// Three weeks of one day: a paused squat at a percentage of the squat,
/// heavier by a patch each week.
Program _plan({List<String> percents = const ['70', '75', '80-85']}) =>
    Program.fromJson({
      'id': 'plan',
      'name': 'Plan',
      'days': [
        {
          'id': 'd1',
          'name': 'Lower',
          'slots': [
            {
              'id': 's',
              'exercise': 'pause',
              'sets': [
                {'x': 3, 'reps': '5', 'percent': percents.first, 'rir': 2},
              ],
              'percentOf': 'squat',
            },
          ],
        },
      ],
      'weeks': [
        {'label': 'Block'},
        for (final percent in percents.skip(1))
          {
            'label': 'Block',
            'patches': {
              's': {
                'sets': [
                  {'x': 3, 'reps': '5', 'percent': percent, 'rir': 2},
                ],
              },
            },
          },
      ],
    });

List<String?> _percents(Slot slot) => [
  for (final set in slot.sets) set.percent?.label,
];

Slot _slot(Program program, int week) => slotIn(program, week, 'd1', 's');

void main() {
  test('every week asks for its own percentage', () {
    final plan = _plan();
    expect(_percents(_slot(plan, 1)), ['70', '70', '70']);
    expect(_percents(_slot(plan, 2)), ['75', '75', '75']);
    expect(_percents(_slot(plan, 3)), ['80-85', '80-85', '80-85']);
    expect(_slot(plan, 3).percentOf, 'squat');
  });

  test('an edit of one week changes the percentage of that week alone', () {
    final edited = editDay(
      _plan(),
      'd1',
      (day) => editSlot(
        day,
        's',
        (slot) => withSets(
          slot,
          working: [
            for (final set in slot.sets)
              withPercent(set, PercentTarget.tryParse('77,5 %')),
          ],
        ),
      ),
      week: 2,
      reach: EditReach.thisWeek,
    );
    expect(_percents(_slot(edited, 1)), ['70', '70', '70']);
    expect(_percents(_slot(edited, 2)), ['77.5', '77.5', '77.5']);
    expect(_slot(edited, 2).percentOf, 'squat');
    expect(_percents(_slot(edited, 3)), ['80-85', '80-85', '80-85']);
  });

  group('editing a slot', () {
    final slot = _slot(_plan(), 1);

    test('changes and clears the percentage', () {
      final set = slot.sets.first;
      const heavier = PercentTarget(80, 80);
      expect(withPercent(set, heavier).percent, heavier);
      expect(withPercent(set, heavier).rir, 2);
      expect(withPercent(set, null).percent, isNull);
      expect(withPercent(set, null).toJson().containsKey('percent'), isFalse);
    });

    test('names whose maximum counts, its own being none', () {
      expect(withPercentOf(slot, 'bench').percentOf, 'bench');
      expect(withPercentOf(slot, 'pause').percentOf, isNull);
      expect(withPercentOf(slot, null).percentOf, isNull);
    });

    test('new sets keep it, another exercise counts from its own', () {
      expect(withSets(slot, working: const []).percentOf, 'squat');
      expect(withExercise(slot, 'leg-press').percentOf, isNull);
      expect(_percents(withExercise(slot, 'leg-press')), ['70', '70', '70']);
      expect(copySlot(slot, note: () => 'Slow.').percentOf, 'squat');
      expect(copySlot(slot, exerciseId: 'leg-press').percentOf, isNull);
    });
  });

  test('a swap counts from the exercise done instead', () {
    final slot = _slot(_plan(), 1);
    final patch = swapExercisePatch('leg-press', slot: slot);
    expect(applySlotPatch(slot, patch).maxExerciseId, 'leg-press');
    final run = ProgramRun(
      program: _plan(),
      cycle: 1,
      changes: [
        SlotChange(
          slotId: 's',
          cycle: 1,
          weekNumber: 1,
          dayId: 'd1',
          patch: patch,
          changedAt: DateTime.utc(2026, 12, 22),
        ),
      ],
    );
    final later = run.day(3, 'd1').slots.single;
    expect(later.maxExerciseId, 'leg-press');
    expect(_percents(later), ['80-85', '80-85', '80-85']);
  });

  test('a lifter who tracks no effort still sees the percentage', () {
    final plain = withoutEffortTargets(_slot(_plan(), 1));
    expect(plain.sets.first.rir, isNull);
    expect(_percents(plain), ['70', '70', '70']);
    expect(plain.percentOf, 'squat');
  });

  test('the plan in one line spans the working sets', () {
    final slot = Slot.fromJson(const {
      'id': 's',
      'exercise': 'squat',
      'warmups': [
        {'percent': '40'},
      ],
      'sets': [
        {'percent': '75'},
        {'percent': '80-85'},
        {'reps': '10'},
      ],
    });
    expect(SlotSummary.of(slot).percent?.label, '75-85');
    expect(SlotSummary.of(withInput(slot)).percent, isNull);
  });

  test('a shared file takes the exercise it counts from with it', () {
    const own = {
      'pause': Exercise(id: 'pause', name: 'Pause Squat', isCustom: true),
      'squat': Exercise(id: 'squat', name: 'My Squat', isCustom: true),
      'other': Exercise(id: 'other', name: 'Other', isCustom: true),
    };
    final file = programPlan(_plan(), own, at: DateTime.utc(2026, 12, 22));
    final back = decodePlanFile(encodePlanFile(file));
    expect({for (final each in back.exercises) each.id}, {'pause', 'squat'});
    final program = back.programs.single.program;
    expect(program.toJson()['days'], _plan().toJson()['days']);
    expect(program.toJson()['weeks'], _plan().toJson()['weeks']);
  });

  group('an updated program', () {
    test('brings its percentages where the lifter left them alone', () {
      final base = _plan();
      final theirs = _plan(percents: const ['72.5', '75', '85']);
      final mine = editDay(
        base,
        'd1',
        (day) => editSlot(
          day,
          's',
          (slot) => withSets(
            slot,
            working: [
              for (final set in slot.sets)
                withPercent(set, const PercentTarget(90, 90)),
            ],
          ),
        ),
        week: 3,
        reach: EditReach.thisWeek,
      );
      final merged = mergeProgram(mine: mine, base: base, theirs: theirs)!;
      expect(_percents(_slot(merged, 1)).first, '72.5');
      expect(_percents(_slot(merged, 2)).first, '75');
      expect(_percents(_slot(merged, 3)).first, '90');
      expect(_slot(merged, 3).percentOf, 'squat');
    });

    test('tells what changed of them', () {
      final changes = planChanges(
        RunPlan(_plan()),
        RunPlan(_plan(percents: const ['72.5', '75', '80-85'])),
        exercises: const {},
        exercisesAfter: const {},
      );
      final change = changes.single;
      expect(change.field, PlanChangeField.percent);
      expect(change.weeks, [1]);
      expect(change.from, ['70', '70', '70']);
      expect(change.to, ['72.5', '72.5', '72.5']);
    });

    test('that newly counts from another exercise leaves a swap alone', () {
      final json = _plan().toJson();
      final days = (json['days']! as List).cast<Map<String, Object?>>();
      (days.single['slots']! as List)
          .cast<Map<String, Object?>>()
          .single
          .remove('percentOf');
      final swap = SlotChange(
        slotId: 's',
        cycle: 1,
        weekNumber: 1,
        dayId: 'd1',
        patch: swapExercisePatch('leg-press'),
        changedAt: DateTime.utc(2026, 12, 22),
      );
      final kept = withoutPinsOfSwapped(
        [swap],
        before: Program.fromJson(json),
        after: _plan(),
      ).single;
      final slot = applySlotPatch(_slot(_plan(), 1), kept.patch!);
      expect(slot.maxExerciseId, 'leg-press');
    });
  });
}

/// The slot logged by time, where a weight has no meaning.
Slot withInput(Slot slot) => applySlotPatch(slot, const {'input': 'time'});
