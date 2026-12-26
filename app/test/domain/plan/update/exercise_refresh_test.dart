import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/update/exercise_refresh.dart';
import 'package:soretoday/domain/plan/update/program_changes.dart';
import 'package:soretoday/domain/plan/update/program_update.dart';

import '../../../support/plan_builders.dart';
import 'update_fixture.dart';

const _old = Exercise(
  id: 'press',
  name: 'A1: Bench Press',
  videoUrl: 'old',
  note: 'Pause.',
  substitutionIds: ['dip'],
);
const _new = Exercise(
  id: 'press',
  name: 'Bench Press',
  videoUrl: 'new',
  note: 'Pause for a second.',
  substitutionIds: ['dip', 'row'],
);
final _former = FormerExercises.of(const [_old]).before(const [_new]);

List<ExerciseRefresh> _refresh(
  Exercise stored, {
  FormerExercises? former,
  Iterable<OtherProgram> others = const [],
}) => refreshedExercises(
  twoDayPlan().withExercises(const [_new, Exercise(id: 'row', name: 'Row')]),
  known: {stored.id: stored},
  former: former ?? _former,
  others: others,
);

List<Object?> _says(Exercise exercise) => [
  for (final field in ExerciseField.values) field.of(exercise),
];

/// Another program with a day of the bench press.
OtherProgram _other({String? note, List<SlotChange> swaps = const []}) => (
  program: Program(
    id: 'other',
    name: 'Other',
    days: [
      Routine(
        id: 'd',
        name: 'Day',
        slots: [planSlot('s', exercise: 'press', note: note)],
      ),
    ],
  ),
  swaps: swaps,
);

void main() {
  group('an exercise the app has', () {
    test('takes the new values where it has the old ones', () {
      final refresh = _refresh(_old).single;
      expect(_says(refresh.to), _says(_new));
      expect((refresh.isRenamed, refresh.hasNewVideo), (true, true));
    });

    test('keeps what somebody changed', () {
      final mine = _old.copyWith(videoUrl: () => 'mine');
      final refresh = _refresh(mine).single;
      expect(refresh.to.videoUrl, 'mine');
      expect(refresh.hasNewVideo, isFalse);
      expect(refresh.to.name, 'Bench Press');
      // A video taken away is not one it never had.
      final without = _old.copyWith(videoUrl: () => null);
      expect(_refresh(without).single.to.videoUrl, isNull);
    });

    test('keeps everything where no older version is known', () {
      expect(_refresh(_old, former: const FormerExercises()), isEmpty);
      expect(_refresh(_new), isEmpty);
    });

    test('gets the equipment nobody knew, and keeps what is known', () {
      List<String>? equipmentAfter(List<String> stored) => refreshedExercises(
        twoDayPlan().withExercises([
          _new.copyWith(equipment: ['barbell', 'bench']),
        ]),
        known: {'press': _new.copyWith(equipment: stored)},
        former: const FormerExercises(),
      ).firstOrNull?.to.equipment;
      expect(equipmentAfter(const []), ['barbell', 'bench']);
      expect(equipmentAfter(const ['smith-machine']), isNull);
    });

    test('is left alone when it is the lifter\'s own', () {
      const own = Exercise(
        id: 'press',
        name: 'A1: Bench Press',
        videoUrl: 'old',
        isCustom: true,
      );
      expect(_refresh(own), isEmpty);
    });

    test('keeps the words another program reads from it', () {
      final read = _refresh(_old, others: [_other()]).single.to;
      expect(_says(read), [
        'Bench Press',
        'new',
        'Pause.',
        ['dip'],
      ]);
      // A slot with a note of its own reads the substitutions only.
      final noted = _refresh(_old, others: [_other(note: 'Slow.')]).single.to;
      expect(noted.note, 'Pause for a second.');
      expect(noted.substitutionIds, ['dip']);
    });

    test('keeps the words a swap in another program reads from it', () {
      final other = (
        program: const Program(id: 'other', name: 'Other'),
        swaps: const [
          SlotChange(
            slotId: 's',
            cycle: 1,
            weekNumber: 1,
            dayId: 'd',
            patch: {'exercise': 'press'},
          ),
        ],
      );
      expect(_refresh(_old, others: [other]).single.to.note, 'Pause.');
    });
  });

  group('an update', () {
    final stored = twoDayPlan().withExercises(const []);
    ProgramUpdate update({
      Iterable<OtherProgram> others = const [],
    }) => planProgramUpdate(
      stored: stored,
      original: stored,
      latest: twoDayPlan(version: '2').withExercises([
        for (final each in updateExercises) each.id == 'press' ? _new : each,
      ]),
      swaps: const [],
      known: {for (final each in updateExercises) each.id: each, 'press': _old},
      former: _former,
      others: others,
    );

    test('says a note is reworded, and a new name is no other exercise', () {
      final result = update();
      expect(
        [for (final change in result.changes) (change.exercise, change.field)],
        [
          ('Bench Press', PlanChangeField.substitutions),
          ('Bench Press', PlanChangeField.note),
        ],
      );
      expect(result.exercises.single.from.name, 'A1: Bench Press');
      // The exercise says it, so the slot need not.
      expect(slotIn(result.program, 1, 'd1', 'd1.press').note, isNull);
    });

    test('has the slot say what the exercise cannot', () {
      final result = update(others: [_other()]);
      expect(result.exercises.single.to.note, 'Pause.');
      final slot = slotIn(result.program, 1, 'd1', 'd1.press');
      expect(slot.note, 'Pause for a second.');
      expect(slot.substitutionIds, ['dip', 'row']);
    });
  });

  group('an exercise that goes by another name', () {
    const ids = {'press-2': 'press', 'dip-2': 'dip', 'gone-2': 'gone'};
    const today = {
      'press': Exercise(id: 'press', name: 'Bench Press'),
      'dip': Exercise(id: 'dip', name: 'EZ-Bar Dip'),
      'row': Exercise(id: 'row', name: 'Row'),
    };
    Program plan(String exercise, {String? later}) => Program.fromJson({
      'id': 'p',
      'name': 'P',
      'days': [
        {
          'id': 'd1',
          'name': 'Day',
          'slots': [
            {
              'id': 'd1.a',
              'exercise': exercise,
              'sets': [<String, Object?>{}],
            },
          ],
        },
      ],
      'weeks': [
        <String, Object?>{},
        {
          'patches': {
            if (later != null) 'd1.a': {'exercise': later},
          },
        },
      ],
    });
    List<ExerciseRename> renames(
      Program stored, {
      List<ExerciseRefresh> refreshes = const [],
    }) => exerciseRenames(
      stored,
      ids,
      refreshes: refreshes,
      known: const {
        'press-2': Exercise(id: 'press-2', name: 'Flat Press '),
        'dip-2': Exercise(id: 'dip-2', name: 'EZ Bar Dip'),
      },
      knownAfter: today,
    );
    const flat = (from: 'Flat Press', to: 'Bench Press');

    test('is one the plan has under a former id, in any week', () {
      expect(renames(plan('press-2')), [flat]);
      expect(renames(plan('row', later: 'press-2')), [flat]);
    });

    test('is none the plan has not, or only spelled otherwise', () {
      expect(renames(plan('row')), isEmpty);
      expect(renames(plan('dip-2')), isEmpty);
      expect(renames(plan('gone-2')), isEmpty);
    });

    test('is told once, also where it gets the name with the update', () {
      final refreshes = [
        ExerciseRefresh(
          from: const Exercise(id: 'press', name: 'Flat Press'),
          to: today['press']!,
        ),
      ];
      expect(renames(plan('press-2'), refreshes: refreshes), [flat]);
      expect(renames(plan('row'), refreshes: refreshes), [flat]);
    });
  });
}
