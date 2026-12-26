import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/activity_picks.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../cardio/shared_cases.dart';

/// What the web stores for an activity the lifter plans is what the app
/// stores: `fixtures/planned-activities.json`.
void main() {
  for (final planned in casesOf(sharedFile('planned-activities'), 'cases')) {
    test('stores ${planned['name']}', () {
      final key = planned['pick']! as String;
      final pick = allActivityPicks.firstWhere((pick) => pick.key == key);
      final session = PlannedSession.ofActivity(
        id: 'p1',
        day: CalendarDay(2026, 12, 24),
        minutes: planned['minutes'] as int?,
        title: planned['title'] as String?,
        strength: switch (planned['strength']) {
          final Json json => StrengthPlan.fromJson(json),
          _ => null,
        },
        activity: ActivityPlan(
          type: pick.plannedType,
          modality: pick.plannedModality,
          distanceKm: (planned['distance_km'] as num?)?.toDouble(),
          effort: Effort.values.byName(planned['effort']! as String),
          importance: ActivityImportance.values.byName(
            planned['importance'] as String? ?? 'routine',
          ),
          repeat: planned['weekly'] == true ? const ActivityRepeat() : null,
        ),
      );
      expect(session.kind.name, planned['kind']);
      expect(asJson(session.toDocument()), planned['document']);

      final read = PlannedSession.fromRow(
        id: 'p1',
        day: session.day,
        kind: session.kind,
        order: 0,
        document: {...planned['document']! as Json}..remove('cardio'),
      );
      expect(read.cardio?.type, session.cardio?.type);
      expect(read.cardio?.modality, session.cardio?.modality);
    });
  }

  for (final built in casesOf(sharedFile('planned-activities'), 'built')) {
    test('reads ${built['name']} built on the web', () {
      final document = built['document']! as Json;
      final session = PlannedSession.fromRow(
        id: 'p1',
        day: CalendarDay(2026, 12, 24),
        kind: PlannedKind.values.byName(built['kind']! as String),
        order: 0,
        document: document,
      );
      // The parts have the shape the app keeps blocks in, and the session
      // says of itself what they add up to.
      final stored = (document['cardio']! as Json)['segments']! as List;
      final parts = [
        for (final part in stored) CardioSegment.fromJson(part as Json),
      ];
      final blocks = blocksOfSegments(parts);
      expect(asJson([for (final part in parts) part.toJson()]), stored);
      expect(
        session.cardio?.type,
        builtSessionType(CardioTemplate.custom, blocks),
      );
      expect(session.minutes, (blocksSeconds(blocks) / 60).round());
      // It starts as those parts, and is written back as it came.
      expect(session.cardio!.built!.segments, parts);
      expect(asJson(session.toDocument()), document);
    });
  }
}
