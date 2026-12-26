import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/week_planner/activity_picks.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/week_progress.dart';
import 'package:soretoday/features/cardio/cardio_metric_fields.dart';

import 'shared_cases.dart';

final Json _file = sharedFile('cardio-plan');

void main() {
  test('the ways to do cardio are the shared ones', () {
    final own = [
      for (final m in CardioModality.values)
        {
          'id': m.id,
          'exercise': cardioExerciseId(m),
          'distance': m.hasDistance,
          'metrics': [
            if (m.metrics.contains(CardioMetric.stroke))
              CardioMetric.stroke.name,
            for (final metric in numberMetricsOf(m)) metric.name,
          ],
          'equipment': cardioEquipmentKeys[m] ?? const <String>[],
        },
    ];
    expect(asJson(own), _file['catalogue']);
  });

  test('a way of doing cardio is planned as the shared activity', () {
    for (final c in casesOf(_file, 'picks')) {
      final pick = ActivityPick.cardio(
        CardioModality.ofId(c['modality'] as String?)!,
      );
      expect({
        'type': pick.plannedType.name,
        'modality': ?pick.plannedModality?.id,
      }, c['planned']);
    }
  });

  for (final c in casesOf(_file, 'starts_as')) {
    test('${c['activity']} for ${c['minutes']} minutes', () {
      final item = activityCardio(
        ActivityPlan.fromJson(c['activity']! as Json)!,
        c['minutes'] as int?,
      );
      expect(
        item == null
            ? null
            : {'modality': item.modality.id, 'type': item.type.name},
        c['cardio'],
      );
    });
  }

  test('an activity is done by the shared kinds of cardio', () {
    for (final c in casesOf(_file, 'fulfilled_by')) {
      final type = ActivityType.ofName(c['type'] as String?)!;
      expect([
        for (final m in CardioModality.values)
          if (fulfils(type, {m})) m.id,
      ], c['by']);
    }
  });
}
