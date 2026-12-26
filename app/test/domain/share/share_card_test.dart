import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/share/share_card.dart';
import 'package:soretoday/domain/stats/records.dart';

final _at = DateTime.utc(2026, 12, 8, 17);

LoggedSet _set({
  num? weight,
  int? reps,
  int? seconds,
  num? meters,
  String? text,
  SetType type = SetType.working,
  int index = 0,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: _at.add(const Duration(minutes: 30)),
  weight: weight,
  reps: reps,
  seconds: seconds,
  meters: meters,
  weightText: text,
);

WorkoutExercise _ex(String id, List<LoggedSet> sets) =>
    WorkoutExercise(exerciseId: id, sets: sets);

Workout _workout(List<WorkoutExercise> exercises) => Workout(
  id: 'w1',
  startedAt: _at,
  completedAt: _at.add(const Duration(minutes: 52)),
  exercises: exercises,
);

void main() {
  group('bestSetOf', () {
    test('a loaded exercise gives the set with the best estimate', () {
      final best = bestSetOf(
        _ex('bench', [
          _set(weight: 20, reps: 10, type: SetType.warmup),
          _set(weight: 100, reps: 5),
          _set(weight: 90, reps: 10),
          _set(weight: 105, reps: 1),
        ]),
      );
      // 90 × 10 → 120 beats 100 × 5 → 116.7 and 105 × 1.
      expect(best, isA<WeightedBest>());
      best as WeightedBest;
      expect(best.weightKg, 90);
      expect(best.reps, 10);
      expect(best.oneRepMaxKg, closeTo(120, 0.001));
    });

    test('past the rep cap the heaviest set stands, more reps on a tie', () {
      final best = bestSetOf(
        _ex('curl', [
          _set(weight: 10, reps: 20),
          _set(weight: 12, reps: 15),
          _set(weight: 12, reps: 18),
        ]),
      );
      best as WeightedBest;
      expect(best.weightKg, 12);
      expect(best.reps, 18);
      expect(best.oneRepMaxKg, isNull);
    });

    test('hidden weights leave the reps of the best set', () {
      final best = bestSetOf(
        _ex('bench', [_set(weight: 100, reps: 5), _set(weight: 90, reps: 10)]),
        hideWeights: true,
      );
      expect(best, isA<RepsBest>());
      expect((best! as RepsBest).reps, 10);
    });

    test('body weight gives the most reps', () {
      final best = bestSetOf(_ex('pullup', [_set(reps: 8), _set(reps: 11)]));
      expect((best! as RepsBest).reps, 11);
    });

    test('a timed exercise gives the longest set', () {
      final best = bestSetOf(
        _ex('plank', [_set(seconds: 45), _set(seconds: 60)]),
      );
      expect((best! as TimedBest).seconds, 60);
    });

    test('a band or a choice gives its label with the most reps', () {
      final best = bestSetOf(
        _ex('band', [
          _set(text: 'Red', reps: 12),
          _set(text: 'Blue', reps: 15),
        ]),
      );
      best as LabelBest;
      expect(best.label, 'Blue');
      expect(best.reps, 15);
    });

    test('cardio adds up time and distance, warm-up included', () {
      final best = bestSetOf(
        _ex('run', [
          _set(seconds: 300, meters: 800, type: SetType.warmup),
          _set(seconds: 1500, meters: 5000),
        ]),
      );
      best as CardioBest;
      expect(best.seconds, 1800);
      expect(best.meters, 5800);
    });

    test('an exercise logged by distance with a time only is cardio', () {
      final best = bestSetOf(
        _ex('row', [_set(seconds: 600)]),
        distanceIds: {'row'},
      );
      best as CardioBest;
      expect(best.seconds, 600);
      expect(best.meters, 0);
    });

    test('nothing done gives nothing', () {
      expect(bestSetOf(_ex('x', [_set(type: SetType.warmup, reps: 5)])), null);
    });
  });

  group('buildShareCard', () {
    test('a workout of warm-ups alone lists them as warm-ups', () {
      final card = buildShareCard(
        _workout([
          _ex('curl', [_set(weight: 40, reps: 10, type: SetType.warmup)]),
          _ex('squat', const []),
        ]),
        options: const ShareOptions(),
      );
      expect(card.rows, hasLength(1));
      final row = card.rows.single;
      expect(row.exerciseId, 'curl');
      expect(row.isWarmup, isTrue);
      expect(row.setCount, 1);
      expect((row.best! as WeightedBest).weightKg, 40);
      expect(card.volumeKg, isNull);
    });

    test('warm-ups stay off the card when work sets were done', () {
      final card = buildShareCard(
        _workout([
          _ex('curl', [_set(weight: 40, reps: 10, type: SetType.warmup)]),
          _ex('bench', [_set(weight: 80, reps: 8)]),
        ]),
        options: const ShareOptions(),
      );
      expect([for (final row in card.rows) row.exerciseId], ['bench']);
      expect(card.rows.single.isWarmup, isFalse);
    });

    final workout = _workout([
      _ex('bench', [_set(weight: 100, reps: 5), _set(weight: 100, reps: 5)]),
      _ex('pullup', [_set(reps: 10)]),
      _ex('run', [_set(seconds: 1200, meters: 4000)]),
      _ex('skipped', const []),
    ]);

    test('totals, rows and records of a workout', () {
      final card = buildShareCard(
        workout,
        options: const ShareOptions(),
        title: 'Push A',
        records: {
          'bench': {RecordKind.weight, RecordKind.oneRepMax},
        },
        bodyWeightKg: 82.4,
      );
      expect(card.title, 'Push A');
      expect(card.duration, const Duration(minutes: 52));
      expect(card.volumeKg, 1000);
      expect(card.meters, 4000);
      expect(card.bodyWeightKg, 82.4);
      expect(card.recordCount, 2);
      expect(
        [for (final row in card.rows) row.exerciseId],
        ['bench', 'pullup', 'run'],
      );
      expect(card.rows.first.setCount, 2);
      expect(card.rows.first.records, contains(RecordKind.weight));
      expect(card.moreExercises, 0);
    });

    test('hidden weights drop every weight figure', () {
      final card = buildShareCard(
        workout,
        options: const ShareOptions(hideWeights: true),
        bodyWeightKg: 82.4,
      );
      expect(card.volumeKg, isNull);
      expect(card.bodyWeightKg, isNull);
      expect(
        card.rows.map((row) => row.best),
        isNot(contains(isA<WeightedBest>())),
      );
      expect((card.rows.first.best! as RepsBest).reps, 5);
    });

    test('hidden body weight drops only the body weight', () {
      final card = buildShareCard(
        workout,
        options: const ShareOptions(hideBodyWeight: true),
        bodyWeightKg: 82.4,
      );
      expect(card.bodyWeightKg, isNull);
      expect(card.volumeKg, 1000);
    });

    test('no volume and no distance when nothing was lifted or run', () {
      final card = buildShareCard(
        _workout([
          _ex('plank', [_set(seconds: 60)]),
        ]),
        options: const ShareOptions(),
      );
      expect(card.volumeKg, isNull);
      expect(card.meters, isNull);
      expect(card.bodyWeightKg, isNull);
    });

    test('a long workout keeps the room of its format', () {
      final long = _workout([
        for (var i = 0; i < 14; i++) _ex('e$i', [_set(reps: 10)]),
      ]);
      final square = buildShareCard(long, options: const ShareOptions());
      expect(square.rows, hasLength(ShareFormat.square.maxRows - 1));
      expect(square.moreExercises, 14 - (ShareFormat.square.maxRows - 1));
      final story = buildShareCard(
        long,
        options: const ShareOptions(format: ShareFormat.story),
      );
      expect(story.rows, hasLength(ShareFormat.story.maxRows - 1));
      expect(story.moreExercises, 14 - (ShareFormat.story.maxRows - 1));
    });
  });

  group('fitRows', () {
    List<ShareExerciseRow> rows(int count, {Set<int> withRecords = const {}}) =>
        [
          for (var i = 0; i < count; i++)
            ShareExerciseRow(
              exerciseId: 'e$i',
              setCount: 1,
              records: withRecords.contains(i) ? {RecordKind.reps} : const {},
            ),
        ];

    List<String> ids(List<ShareExerciseRow> rows) => [
      for (final row in rows) row.exerciseId,
    ];

    test('rows that fit all stay', () {
      expect(ids(fitRows(rows(5), 5)), ['e0', 'e1', 'e2', 'e3', 'e4']);
    });

    test('too many rows leave one line for the rest', () {
      expect(ids(fitRows(rows(6), 5)), ['e0', 'e1', 'e2', 'e3']);
    });

    test('records are kept first, in the order trained', () {
      expect(ids(fitRows(rows(8, withRecords: {5, 7}), 4)), ['e0', 'e5', 'e7']);
    });

    test('formats are exactly their pixel sizes', () {
      expect(
        (ShareFormat.square.width, ShareFormat.square.height),
        (1080, 1080),
      );
      expect((ShareFormat.story.width, ShareFormat.story.height), (1080, 1920));
      expect(
        ShareFormat.story.maxRows,
        greaterThan(ShareFormat.square.maxRows),
      );
    });
  });
}
