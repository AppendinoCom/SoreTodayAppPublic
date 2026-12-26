import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_event.dart';

void main() {
  final at = DateTime.utc(2026, 12, 9, 17, 5);

  test('a logged set goes out and comes back the same', () {
    final event = SetLogged(
      id: 'e1',
      at: at,
      workoutId: 'w1',
      set: const WatchSetRef(
        exerciseKey: 'd1.press/press',
        type: SetType.working,
        index: 1,
      ),
      values: const WatchSetValues(weight: 32.5, reps: 8),
    );
    final json = event.toJson();
    expect(json, {
      'v': 1,
      'id': 'e1',
      'at': '2026-12-09T17:05:00.000Z',
      'kind': 'setLogged',
      'workoutId': 'w1',
      'exerciseKey': 'd1.press/press',
      'setType': 'working',
      'index': 1,
      'weight': 32.5,
      'reps': 8,
    });
    final back = WatchEvent.fromJson(json)! as SetLogged;
    expect(back.set.index, 1);
    expect(back.values.weight, 32.5);
    expect(back.values.reps, 8);
    expect(back.at, at);
  });

  test('reads every kind the watch sends', () {
    Map<String, Object?> base(String kind) => {
      'v': 1,
      'id': 'e',
      'at': at.toIso8601String(),
      'kind': kind,
      'workoutId': 'w1',
      'exerciseKey': 'k',
      'setType': 'warmup',
      'index': 0,
    };
    expect(WatchEvent.fromJson(base('setEdited')), isA<SetEdited>());
    expect(WatchEvent.fromJson(base('setSkipped')), isA<SetSkipped>());
    expect(
      WatchEvent.fromJson(base('exerciseSkipped')),
      isA<ExerciseSkipped>(),
    );
    final completed =
        WatchEvent.fromJson(base('exerciseCompleted'))! as ExerciseCompleted;
    expect((completed.workoutId, completed.exerciseKey), ('w1', 'k'));
    expect(completed.toJson()['kind'], 'exerciseCompleted');
    expect(WatchEvent.fromJson(completed.toJson()), isA<ExerciseCompleted>());
    expect(WatchEvent.fromJson(base('sessionStarted')), isA<SessionStarted>());
    expect(WatchEvent.fromJson(base('startRequested')), isA<StartRequested>());
    final finished =
        WatchEvent.fromJson({...base('workoutFinished'), 'healthSaved': true})!
            as WorkoutFinished;
    expect(finished.healthSaved, isTrue);
  });

  test('reps sent as a decimal by the watch still read', () {
    final event =
        WatchEvent.fromJson({
              'v': 1,
              'id': 'e',
              'at': at.toIso8601String(),
              'kind': 'setLogged',
              'workoutId': 'w1',
              'exerciseKey': 'k',
              'setType': 'working',
              'index': 0,
              'reps': 8.0,
            })!
            as SetLogged;
    expect(event.values.reps, 8);
  });

  test('drops what it cannot read', () {
    final good = {
      'v': 1,
      'id': 'e',
      'at': at.toIso8601String(),
      'kind': 'startRequested',
    };
    expect(WatchEvent.fromJson({...good, 'v': 2}), isNull);
    expect(WatchEvent.fromJson({...good, 'kind': 'dance'}), isNull);
    expect(WatchEvent.fromJson({...good, 'at': 'yesterday'}), isNull);
    expect(
      WatchEvent.fromJson({...good, 'kind': 'setLogged', 'workoutId': 'w'}),
      isNull,
    );
    expect(
      WatchEvent.fromJson({
        ...good,
        'kind': 'setSkipped',
        'workoutId': 'w',
        'exerciseKey': 'k',
        'setType': 'superset',
        'index': 0,
      }),
      isNull,
    );
  });
}
