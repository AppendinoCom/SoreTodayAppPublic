import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Lower on Saturday, the day of [trainingNow].
const _program = Program(
  id: 'lp',
  name: 'Saturday Legs',
  days: [
    Routine(
      id: 'lo',
      name: 'Lower',
      slots: [
        Slot(
          id: 'lo.squat',
          exerciseId: 'squat',
          sets: [PlannedSet(), PlannedSet(), PlannedSet()],
        ),
      ],
    ),
  ],
  weeks: [ProgramWeek()],
  schedule: [ScheduleEntry(weekday: 6, dayId: 'lo')],
);

const _text =
    'Lighter Saturday Lower: one set fewer on each leg lift, each stopped a '
    'rep further from failure. Your ride is tomorrow.';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    final programs = ProgramRepository(db);
    await programs.save(_program);
    await programs.activate('lp', cycle: 1, at: trainingNow);
    await PlannedSessionRepository(db).save(
      PlannedSession.ofActivity(
        id: 'ride',
        day: CalendarDay(2026, 12, 6),
        minutes: 120,
        activity: const ActivityPlan(
          type: ActivityType.ride,
          importance: ActivityImportance.key,
        ),
      ),
    );
  });
  tearDown(() => db.close());

  testWidgets('Today proposes a milder leg day before a key ride, and a '
      'declined proposal stays gone', (tester) async {
    await pumpFitbodApp(tester, db);
    final text = find.text(_text);
    await reveal(tester, text);
    expect(text, findsOneWidget);
    final decline = find.byKey(const ValueKey('pp_decline'));
    await reveal(tester, decline);
    await tester.tap(decline);
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
    final ride = (await PlannedSessionRepository(
      db,
    ).week(CalendarDay(2026, 12, 6))).single;
    expect(ride.activity!.answers.values.single.name, 'declined');
    await closeApp(tester);
  });

  testWidgets('the proposal sits in the card above Start; accepted it '
      'can be undone', (tester) async {
    await pumpFitbodApp(tester, db);
    final hero = find.byKey(const ValueKey('today_hero_proposal'));
    expect(hero, findsOneWidget);
    expect(
      find.descendant(of: hero, matching: find.text(_text)),
      findsOneWidget,
    );
    final accept = find.byKey(const ValueKey('pp_accept'));
    await reveal(tester, accept);
    await tester.tap(accept);
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
    expect(find.byKey(const ValueKey('today_hero_planned')), findsOneWidget);
    Future<String?> answer() async =>
        (await PlannedSessionRepository(db).week(CalendarDay(2026, 12, 6)))
            .single
            .activity!
            .answers
            .values
            .firstOrNull
            ?.name;
    expect(await answer(), 'lighter');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsOneWidget);
    expect(await answer(), isNull);
    await closeApp(tester);
  });
}
