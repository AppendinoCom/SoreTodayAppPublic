import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_patch.dart';
import 'package:soretoday/domain/plan/without_effort.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/workout_sheet/workout_day.dart';

final _slot = Slot.fromJson({
  'id': 's',
  'exercise': 'press',
  'warmups': [<String, Object?>{}],
  'sets': [
    {'reps': '6-8', 'rir': 1, 'rest': 150},
    {'reps': '8-10', 'rir': 0},
  ],
  'extensions': [
    {'type': 'myoRep', 'rir': 0},
  ],
});

void main() {
  group('a plan\'s own choice', () {
    test('wins over the setting either way; none follows it', () {
      expect(tracksEffort(setting: false, own: EffortTracking.on), isTrue);
      expect(tracksEffort(setting: true, own: EffortTracking.off), isFalse);
      expect(tracksEffort(setting: true), isTrue);
      expect(tracksEffort(setting: false), isFalse);
    });

    test('a program decides for its days before the routine they carry', () {
      expect(
        workoutTracksEffort(
          setting: true,
          programEffort: EffortTracking.off,
          routineEffort: EffortTracking.on,
        ),
        isFalse,
      );
      expect(
        workoutTracksEffort(setting: true, routineEffort: EffortTracking.off),
        isFalse,
      );
    });

    test('is kept with a routine and a program, and left out when there is '
        'none', () {
      final routine = const Routine(
        id: 'r',
        name: 'Upper',
      ).withEffort(EffortTracking.off);
      expect(routine.toJson()['effort'], 'off');
      expect(Routine.fromJson(routine.toJson()).effort, EffortTracking.off);
      expect(routine.copyWith(name: 'Push').effort, EffortTracking.off);
      expect(
        const Routine(id: 'r', name: '').toJson(),
        isNot(contains('effort')),
      );

      final program = const Program(
        id: 'p',
        name: 'P',
      ).withEffort(EffortTracking.on);
      expect(Program.fromJson(program.toJson()).effort, EffortTracking.on);
      expect(Program.fromJson({'id': 'p', 'name': 'P'}).effort, isNull);
    });
  });

  group('without effort', () {
    test('no set aims for a RIR; reps, rest, warm-ups and set types stay', () {
      final plain = withoutEffortTargets(_slot);
      expect(plain.sets.map((set) => set.rir), everyElement(isNull));
      expect(plain.sets.map((set) => set.type), _slot.sets.map((s) => s.type));
      expect(plain.sets[1].reps?.label, '6-8');
      expect(plain.sets[1].restSeconds, 150);
    });

    test('a whole routine reads without targets', () {
      final plan = withoutEffort(Routine(id: 'r', name: 'R', slots: [_slot]));
      expect(
        plan.slots.single.sets.map((set) => set.rir),
        everyElement(isNull),
      );
    });
  });

  group('a change to a slot', () {
    test('is the fields that changed, and nothing when none did', () {
      final rested = applySlotPatch(_slot, {'restNote': '2 min'});
      expect(slotEditPatch(_slot, rested), {'restNote': '2 min'});
      expect(slotEditPatch(_slot, _slot), isEmpty);
      expect(slotEditPatch(rested, _slot), {'restNote': null});
    });

    test('laid over an earlier one keeps what the later one leaves', () {
      expect(
        mergeSlotPatches({'restNote': '90 s', 'note': 'x'}, {'note': 'y'}),
        {'restNote': '90 s', 'note': 'y'},
      );
    });

    test('for one workout applies to its slot of the day only', () {
      final day = Routine(
        id: 'd',
        name: 'D',
        slots: [
          _slot,
          const Slot(id: 't', exerciseId: 'fly'),
        ],
      );
      final today = withWorkoutChanges(day, {
        's': {'restNote': '2 min'},
        'gone': {'restNote': '1 min'},
      });
      expect(today.slots.first.restNote, '2 min');
      expect(today.slots.last.restNote, isNull);
      expect(withWorkoutChanges(day, const {}), same(day));
    });
  });

  test('the shown plan drops effort only where it is not tracked', () {
    final day = Routine(id: 'd', name: 'D', slots: [_slot]);
    expect(shownPlan(day, tracksEffort: true), same(day));
    expect(
      shownPlan(day, tracksEffort: false)!.slots.single.sets.first.type,
      SetType.warmup,
    );
    expect(shownPlan(null, tracksEffort: false), isNull);
  });
}
