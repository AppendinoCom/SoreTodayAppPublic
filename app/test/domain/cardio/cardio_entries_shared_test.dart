import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';

import 'shared_cases.dart';

final Json _file = sharedFile('cardio-entries');

/// Metrics that hold nothing are written as no metrics at all.
Object? _json(CardioMetrics? metrics) => asJson(metrics?.toJson());

void main() {
  for (final c in casesOf(_file, 'entries')) {
    test('${c['entry']}', () {
      final json = c['entry']! as Json;
      final modality = CardioModality.ofId(json['modality'] as String?)!;
      final workout = cardioEntryWorkout(
        CardioEntry(
          modality: modality,
          start: DateTime.parse(json['start']! as String),
          seconds: json['seconds']! as int,
          meters: json['meters'] as num?,
          metrics: CardioMetrics.fromJson(json['metrics']),
        ),
        id: 'w',
        name: 'Session',
        exerciseId: cardioExerciseId(modality),
      );
      final done = workout.exercises.single;
      final set = done.sets.single;
      expect({
        'completed_at': workout.completedAt!.toIso8601String(),
        'exercise': done.exerciseId,
        'slot': done.slotId,
        'plan': asJson(workout.plan!.toJson()),
        'set': {
          'seconds': set.seconds,
          'meters': set.meters,
          'cardio': _json(set.cardio),
        },
      }, c['workout']);
    });
  }

  test('details of a whole session go onto its sets', () {
    for (final c in casesOf(_file, 'spread')) {
      final spread = spreadOverSession(
        CardioMetrics.fromJson(c['metrics'])!,
        c['sets']! as int,
      );
      expect(spread.map(_json).toList(), c['result']);
    }
  });

  test('details join those a set has', () {
    for (final c in casesOf(_file, 'merge')) {
      final merged = mergeMetrics(
        CardioMetrics.fromJson(c['old']),
        CardioMetrics.fromJson(c['given']) ?? const CardioMetrics(),
      );
      expect(_json(merged), c['result']);
    }
  });
}
