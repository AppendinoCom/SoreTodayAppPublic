import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/share/share_card.dart';
import 'package:soretoday/domain/stats/records.dart';

typedef Json = Map<String, dynamic>;

final _at = DateTime.utc(2026, 12, 22, 18);

LoggedSet _set(Json json) => LoggedSet(
  type: SetType.fromJson(json['type'] as String),
  index: 0,
  loggedAt: _at,
  weight: json['weight'] as num?,
  weightText: json['weight_text'] as String?,
  reps: json['reps'] as int?,
  seconds: json['seconds'] as int?,
  meters: json['meters'] as num?,
);

Json? _best(BestSet? best) => switch (best) {
  null => null,
  WeightedBest(:final weightKg, :final reps) => {
    'kind': 'weighted',
    'weight': weightKg,
    'reps': reps,
  },
  RepsBest(:final reps) => {'kind': 'reps', 'reps': reps},
  TimedBest(:final seconds) => {'kind': 'timed', 'seconds': seconds},
  LabelBest(:final label, :final reps) => {
    'kind': 'label',
    'label': label,
    'reps': reps,
  },
  CardioBest(:final seconds, :final meters) => {
    'kind': 'cardio',
    'seconds': seconds,
    'meters': meters,
  },
};

/// What the image of a finished workout shows. The web draws it too
/// (`shareCard.shared.test.ts`), over the shared cases of
/// `fixtures/share-card.json`.
void main() {
  final fixture = jsonDecode(
    File('../fixtures/share-card.json').readAsStringSync(),
  ) as Json;
  for (final entry in (fixture['cases'] as List).cast<Json>()) {
    test(entry['name'] as String, () {
      final card = buildShareCard(
        Workout(
          id: 'w',
          startedAt: _at,
          completedAt: _at.add(const Duration(hours: 1)),
          exercises: [
            for (final json in (entry['exercises'] as List).cast<Json>())
              WorkoutExercise(
                exerciseId: json['exercise'] as String,
                sets: [
                  for (final set in (json['sets'] as List).cast<Json>())
                    _set(set),
                ],
              ),
          ],
        ),
        options: ShareOptions(
          format: ShareFormat.values.byName(entry['format'] as String),
          hideWeights: entry['hide_weights'] as bool,
          hideBodyWeight: entry['hide_body_weight'] as bool,
        ),
        records: {
          for (final MapEntry(:key, :value)
              in (entry['records'] as Json).entries)
            key: {
              for (final kind in (value as List).cast<String>())
                RecordKind.values.byName(kind),
            },
        },
        distanceIds: (entry['distance_ids'] as List).cast<String>().toSet(),
        bodyWeightKg: (entry['body_weight'] as num?)?.toDouble(),
      );
      expect({
        'volume': card.volumeKg,
        'meters': card.meters,
        'body_weight': card.bodyWeightKg,
        'records': card.recordCount,
        'more': card.moreExercises,
        'rows': [
          for (final row in card.rows)
            {
              'exercise': row.exerciseId,
              'sets': row.setCount,
              'warmup': row.isWarmup,
              'best': _best(row.best),
              'records': [for (final kind in row.records) kind.name],
            },
        ],
      }, entry['card']);
    });
  }
}
