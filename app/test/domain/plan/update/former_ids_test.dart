import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/update/exercise_refresh.dart';
import 'package:soretoday/domain/plan/update/former_ids.dart';

const _ids = {'press-2': 'press', 'row-2': 'row'};

/// A day of [exercise], with whatever else its slot says.
Program _plan(String exercise, [Map<String, Object?> slot = const {}]) =>
    Program.fromJson({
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
              ...slot,
            },
          ],
        },
      ],
    });

void main() {
  group('a stored document', () {
    test('has the ids of today as values and as keys, and nothing else', () {
      expect(
        documentOfToday({
          'press-2': {'note': 'Like press-2.'},
          'order': ['d1.press-2', 'row-2', 'dip'],
          'sets': 3,
          'weight': 10.5,
          'none': null,
        }, _ids),
        {
          'press': {'note': 'Like press-2.'},
          'order': ['d1.press-2', 'row', 'dip'],
          'sets': 3,
          'weight': 10.5,
          'none': null,
        },
      );
    });

    test('offers an exercise once, and never in place of itself', () {
      expect(
        documentOfToday({
          'exercise': 'press-2',
          'subs': ['row-2', 'press', 'row', 'dip'],
        }, _ids),
        {
          'exercise': 'press',
          'subs': ['row', 'dip'],
        },
      );
    });
  });

  test('a program offers an exercise once, and never in place of itself', () {
    final plan = _plan('press-2', {
      'subs': ['row-2', 'press', 'row', 'dip'],
    });
    final slot = withIdsOfToday(plan, _ids).days.single.slots.single;
    expect(slot.exerciseId, 'press');
    expect(slot.substitutionIds, ['row', 'dip']);
  });

  group('a plan that relies on what a former exercise says', () {
    const old = Exercise(
      id: 'press-2',
      name: 'Press',
      note: 'Pause.',
      substitutionIds: ['row-2'],
    );
    const now = Exercise(
      id: 'press',
      name: 'Press',
      note: 'Touch and go.',
      substitutionIds: ['row'],
    );
    Map<String, Object?> kept(
      Program plan, {
      List<Exercise> known = const [old, now],
    }) => withFormerDefaults(
      plan,
      _ids,
      known: {for (final each in known) each.id: each},
    ).days.single.slots.single.toJson();

    test('says it itself where the exercise of today says something else', () {
      final slot = kept(_plan('press-2'));
      expect(slot['note'], 'Pause.');
      // The same one stands in for both.
      expect(slot.containsKey('subs'), isFalse);
    });

    test('keeps the words of its own', () {
      expect(kept(_plan('press-2', {'note': 'Slow.'}))['note'], 'Slow.');
    });

    test('has nothing to say where they agree, or nobody knows', () {
      expect(kept(_plan('press'))['note'], isNull);
      expect(kept(_plan('press-2'), known: [old])['note'], isNull);
      expect(kept(_plan('press-2'), known: [now])['note'], isNull);
    });
  });

  test('an exercise the app has under a former id only counts as known', () {
    const old = Exercise(id: 'press-2', name: 'Press', note: 'Pause.');
    const row = Exercise(id: 'row', name: 'Row');
    const second = Exercise(id: 'row-2', name: 'Second Row');
    final known = knownToday({
      for (final each in [old, row, second]) each.id: each,
    }, _ids);
    expect(known['press']!.id, 'press');
    expect(known['press']!.note, 'Pause.');
    expect(known['row']!.name, 'Row');
  });

  group('the video of an exercise that was there twice', () {
    const latest = [Exercise(id: 'press', name: 'Press', videoUrl: 'today')];
    final former = FormerExercises(const {}, _ids)
        .merged([
          FormerExercises.of(const [
            Exercise(id: 'press', name: 'Press', videoUrl: 'old'),
            Exercise(id: 'press-2', name: 'Press', videoUrl: 'older'),
          ]),
        ])
        .before(latest);
    Map<String, String?> chosen({String? before, String? now = 'old'}) =>
        videosSetBefore(
          const {'press-2': 'press'},
          latest: latest,
          known: {
            'press': Exercise(id: 'press', name: 'Press', videoUrl: now),
            'press-2': Exercise(id: 'press-2', name: 'Press', videoUrl: before),
          },
          former: former,
        );

    test('is the one the lifter chose, or none where they took it away', () {
      expect(chosen(before: 'mine'), {'press': 'mine'});
      expect(chosen(), {'press': null});
    });

    test('is the program\'s where they chose none', () {
      expect(chosen(before: 'older'), isEmpty);
      expect(chosen(before: 'today'), isEmpty);
    });

    test('is the one they chose under the id of today, where both are', () {
      expect(chosen(before: 'mine', now: 'also mine'), isEmpty);
    });
  });
}
