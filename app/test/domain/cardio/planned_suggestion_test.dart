import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/planned_suggestion.dart';

/// Today's planned cardio is today's suggestion: the plan's activity and
/// time, never the app's own pick.
void main() {
  final now = DateTime(2026, 12, 15, 8);
  final context = CardioContext(
    now: now,
    available: availableModalities(null),
    prefs: const CardioPrefs(),
  );

  test('the planned rowing, for its minutes', () {
    final s = suggestPlannedCardio(
      context,
      type: CardioSessionType.easy,
      modality: CardioModality.rowing,
      minutes: 35,
    );
    expect(s.session.modality, CardioModality.rowing);
    expect(s.session.type, CardioSessionType.easy);
    expect(s.session.minutes, 35);
    expect(s.reason, SuggestionReason.planned);
  });

  test('easy only keeps the activity and time, not the intervals', () {
    final s = suggestPlannedCardio(
      context,
      type: CardioSessionType.intervals,
      modality: CardioModality.rowing,
      minutes: 30,
      easyOnly: true,
    );
    expect(s.session.modality, CardioModality.rowing);
    expect(s.session.type, CardioSessionType.easy);
  });

  test('a session built from blocks stays as built, but not on an easy '
      'day', () {
    final built = CardioSession(
      type: CardioSessionType.intervals,
      modality: CardioModality.rowing,
      segments: [
        for (var i = 0; i < 4; i++)
          const CardioSegment(
            target: CardioTarget(kind: SegmentKind.work, effort: 8),
            seconds: 240,
          ),
      ],
    );
    CardioSession suggested({required bool easyOnly}) => suggestPlannedCardio(
      context,
      type: built.type,
      modality: built.modality,
      minutes: 16,
      built: built,
      easyOnly: easyOnly,
    ).session;
    expect(suggested(easyOnly: false).segments, built.segments);
    expect(suggested(easyOnly: true).type, CardioSessionType.easy);
  });
}
