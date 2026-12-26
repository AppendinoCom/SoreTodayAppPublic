import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../workout/workout_harness.dart';
import 'cardio_app.dart';

/// Rowing the lifter put on today themselves, with no week plan accepted:
/// a session of their own (`fixed`), as the week screen's Add stores it.
PlannedSession get _ownRowing => PlannedSession(
  id: 'own-rowing',
  day: CalendarDay.of(trainingNow),
  kind: PlannedKind.cardio,
  minutes: 35,
  reason: PlanReason.yourPlan,
  fixed: true,
  cardio: const CardioItem(
    type: CardioSessionType.easy,
    modality: CardioModality.rowing,
  ),
  activity: const ActivityPlan(
    type: ActivityType.sport,
    modality: CardioModality.rowing,
  ),
);

/// Rowing planned for today, and the Cardio screen said "no cardio yet
/// today" and offered an easy run outside: the lifter's own activities
/// were read only once a week plan was accepted, and the suggestion
/// never looked at the plan at all.
void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Finder inSuggestion(String text) => find.descendant(
    of: find.byKey(const Key('cardio_suggestion')),
    matching: find.textContaining(text),
  );

  testWidgets('own rowing on today is today\'s cardio, not a run outside', (
    tester,
  ) async {
    await PlannedSessionRepository(db).save(_ownRowing);
    await pumpCardioApp(
      tester,
      db,
      now: () => trainingNow,
      signals: FakeRestSignals(),
    );
    await openCardio(tester);

    expect(find.text("For today: it's on today's plan."), findsOneWidget);
    expect(find.text('For today: no cardio yet today.'), findsNothing);
    expect(inSuggestion('Rowing machine'), findsWidgets);
    expect(inSuggestion('Run outside'), findsNothing);
    expect(inSuggestion('35 min'), findsWidgets);
  });
}
