import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';

const _first = Exercise(id: 'a', name: 'A1: Curl', substitutionIds: ['b']);
const _second = Exercise(id: 'a', name: 'Curl', videoUrl: 'v');

void main() {
  test('only what is no longer said is noted, "nothing" included', () {
    final former = FormerExercises.of(const [
      _first,
      _second,
      Exercise(id: 'gone', name: 'Gone'),
    ]).before(const [_second]);
    expect(former.hasSaid('a', ExerciseField.name, 'A1: Curl'), isTrue);
    expect(former.hasSaid('a', ExerciseField.name, 'Curl'), isFalse);
    expect(former.hasSaid('a', ExerciseField.video, null), isTrue);
    expect(former.hasSaid('a', ExerciseField.subs, ['b']), isTrue);
    expect(former.hasSaid('a', ExerciseField.note, null), isFalse);
    expect(former.hasSaid('gone', ExerciseField.name, 'Gone'), isFalse);
  });

  test('what another file has can be left out', () {
    final all = FormerExercises.of(const [_first, _second]);
    final left = all.without(FormerExercises.of(const [_second]));
    expect(left.hasSaid('a', ExerciseField.name, 'A1: Curl'), isTrue);
    expect(left.hasSaid('a', ExerciseField.name, 'Curl'), isFalse);
    expect(all.without(all).isEmpty, isTrue);
  });

  test('the file reads back and is the same in any order', () {
    final one = FormerExercises.of(const [_first, _second]);
    final other = FormerExercises.of(const [_second]).merged([
      FormerExercises.of(const [_first]),
      one,
    ]);
    expect(other.encode(), one.encode());
    expect(FormerExercises.decode(one.encode()).encode(), one.encode());
  });

  test('the slots a program no longer has are known, under both ids', () {
    Program plan(String id, List<String> slots) => Program.fromJson({
      'id': id,
      'name': 'Plan',
      'days': [
        {
          'id': 'd1',
          'name': 'Day',
          'slots': [
            for (final slot in slots)
              {
                'id': slot,
                'exercise': 'a',
                'sets': [<String, Object?>{}],
              },
          ],
        },
      ],
    });
    final now = plan('plan', ['d1.a']);
    final former = FormerExercises(const {}, const {'c-2': 'c'})
        .merged([
          FormerExercises.ofProgram(plan('old', ['d1.a', 'd1.b'])),
          FormerExercises.ofProgram(plan('plan', ['d1.a', 'd1.c-2'])),
        ])
        .before(
          const [Exercise(id: 'c', name: 'Curl')],
          programs: {
            now: ['old'],
          },
        );
    expect(former.slotsBefore('plan'), {'d1.b', 'd1.c-2', 'd1.c'});
    expect(former.slotsBefore('another'), isEmpty);

    final read = FormerExercises.decode(former.encode());
    expect(read.slotsBefore('plan'), former.slotsBefore('plan'));
    expect(read.hasSaid('slots', ExerciseField.name, null), isFalse);
    expect(former.without(former).isEmpty, isTrue);
  });

  group('an exercise that was there twice', () {
    final before = FormerExercises.of(const [
      Exercise(id: 'a', name: 'Curl', substitutionIds: ['b-2', 'c']),
      Exercise(id: 'a-2', name: 'Curl', videoUrl: 'v'),
      Exercise(id: 'b', name: 'Row', substitutionIds: ['c', 'b-2']),
      Exercise(id: 'b-2', name: 'Row'),
      Exercise(id: 'c', name: 'Dip'),
    ]);
    const today = [
      Exercise(id: 'a', name: 'Curl', substitutionIds: ['c']),
      Exercise(id: 'b', name: 'Row', videoUrl: 'v'),
      Exercise(id: 'c', name: 'Dip', substitutionIds: ['b']),
    ];
    final former = FormerExercises(const {}, const {
      'a-2': 'a',
      'b-2': 'b',
      'gone-2': 'gone',
    }).merged([before]).before(today);

    test('is found by its former id, where a program has it today', () {
      expect(former.ids, {'a-2': 'a', 'b-2': 'b'});
      expect(former.idsBefore([today.first]), {'a-2': 'a'});
      expect(former.idsBefore([today.last]), isEmpty);
    });

    test('keeps what was said under that id', () {
      expect(former.hasSaid('a-2', ExerciseField.video, 'v'), isTrue);
      expect(former.hasSaid('a-2', ExerciseField.video, 'mine'), isFalse);
    });

    test('is the same substitution under either id', () {
      bool said(String id, List<String> subs) =>
          former.hasSaid(id, ExerciseField.subs, subs);
      expect(said('a', ['b-2', 'c']), isTrue);
      expect(said('a', ['b', 'c']), isTrue);
      // Its other half does not stand in for it any more.
      expect(said('b', ['c']), isTrue);
      expect(said('a', ['c', 'b']), isFalse);
    });

    test('reads back from the file with everything said', () {
      final read = FormerExercises.decode(former.encode());
      expect(read.encode(), former.encode());
      expect(read.ids, former.ids);
      expect(read.hasSaid('a-2', ExerciseField.video, 'v'), isTrue);
    });
  });
}
