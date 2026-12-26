import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/routine_folder_copy.dart';
import 'package:soretoday/domain/model/program.dart';

import '../../support/test_database.dart';

/// A folder of two routines. The first plans a curl with a technique and a
/// row that leaves its note and substitutions to the exercise.
final _folder = Program.fromJson({
  'id': 'folder',
  'name': 'Full Body 2x',
  'techniques': [
    {'id': 'cheat', 'name': 'Cheat Reps', 'description': 'Swing a little.'},
  ],
  'exercises': [
    {
      'id': 'row',
      'name': 'Row',
      'note': 'Pull to the hips.',
      'subs': ['pull-up'],
    },
    {
      'id': 'curl',
      'name': 'Curl',
      'note': '',
      'subs': ['row'],
    },
    {'id': 'pull-up', 'name': 'Pull-Up'},
    {'id': 'squat', 'name': 'Squat', 'note': ''},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Full Body #1',
      'note': 'Estimated time: 60-90 min.',
      'slots': [
        {
          'id': 'd1.row',
          'exercise': 'row',
          'sets': [
            {'reps': '8-10', 'rir': 2},
          ],
          'superset': 'A',
        },
        {
          'id': 'd1.curl',
          'exercise': 'curl',
          'sets': [
            {'reps': '12-15', 'rir': 0, 'technique': 'cheat-reps'},
          ],
          'technique': 'cheat',
          'note': 'Slowly.',
          'subs': ['pull-up'],
          'superset': 'A',
        },
      ],
    },
    {
      'id': 'd2',
      'name': 'Full Body #2',
      'slots': [
        {
          'id': 'd2.squat',
          'exercise': 'squat',
          'sets': [
            {'reps': '5'},
          ],
        },
      ],
    },
  ],
});

RoutineFolderCopy _copy({
  List<String> folderNames = const [],
  String Function()? newId,
}) => copyOfRoutineFolder(
  _folder,
  folderNames: folderNames,
  newId: newId ?? countingIds(),
);

void main() {
  test('a folder keeps its routines, their order and what they plan', () {
    final copy = _copy();
    expect(copy.folder.name, 'Full Body 2x');
    expect(
      [for (final routine in copy.routines) routine.name],
      ['Full Body #1', 'Full Body #2'],
    );
    final first = copy.routines.first;
    expect(first.note, 'Estimated time: 60-90 min.');
    expect(first.slots.map((slot) => slot.exerciseId), ['row', 'curl']);
    expect(first.slots.map((slot) => slot.supersetGroup), ['A', 'A']);
    expect(first.slots.last.sets.single.technique, 'cheat-reps');
    expect(first.slots.last.sets.single.rir, 0);
  });

  test('everything in a copy has an id of its own', () {
    final newId = countingIds();
    List<String> ids(RoutineFolderCopy copy) => [
      copy.folder.id,
      for (final routine in copy.routines) ...[
        routine.id,
        for (final slot in routine.slots) slot.id,
      ],
    ];
    final all = [...ids(_copy(newId: newId)), ...ids(_copy(newId: newId))];
    expect(all, hasLength(12));
    expect(all.toSet(), hasLength(12));
    expect(all, everyElement(startsWith('id-')));
  });

  test('a slot says itself what the folder says about it', () {
    final [row, curl] = _copy().routines.first.slots;
    expect(row.note, 'Pull to the hips.');
    expect(row.substitutionIds, ['pull-up']);
    // Nothing else in the app explains the technique of a routine.
    expect(curl.note, 'Slowly.\n\nCheat Reps: Swing a little.');
    expect(curl.substitutionIds, ['pull-up']);
    // Also that there is nothing to say: the lifter's exercise may have a
    // note from another program.
    final squat = _copy().routines.last.slots.single;
    expect(squat.note, '');
    expect(squat.substitutionIds, isEmpty);
  });

  test('a folder added again gets the next number', () {
    expect(_copy(folderNames: ['Other']).folder.name, 'Full Body 2x');
    expect(
      _copy(folderNames: ['full body 2x ']).folder.name,
      'Full Body 2x (2)',
    );
    expect(
      _copy(folderNames: ['Full Body 2x', 'Full Body 2x (2)']).folder.name,
      'Full Body 2x (3)',
    );
  });

  test('a single routine says which folder it is from', () {
    final newId = countingIds();
    final first = copyOfFolderRoutine(
      _folder,
      'd1',
      routineNames: const [],
      newId: newId,
    );
    expect(first.name, 'Full Body #1');
    expect(first.note, 'Full Body 2x\nEstimated time: 60-90 min.');
    expect(first.slots, hasLength(2));

    final second = copyOfFolderRoutine(
      _folder,
      'd2',
      routineNames: const ['Full Body #2'],
      newId: newId,
    );
    expect(second.name, 'Full Body #2 (2)');
    expect(second.note, 'Full Body 2x');
    expect(second.id, isNot(first.id));
  });

  test('a single routine brings only the exercises it can lead to', () {
    final routine = copyOfFolderRoutine(
      _folder,
      'd1',
      routineNames: const [],
      newId: countingIds(),
    );
    expect(
      exercisesOfRoutine(routine, _folder).map((exercise) => exercise.id),
      ['row', 'curl', 'pull-up'],
    );
  });
}
