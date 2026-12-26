import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/account/plan_manager_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/coaching/plan_manager.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/features/week_planner/planner_providers.dart';

import '../../support/test_database.dart';

/// Monday 7 December 2026, 9:00.
final _now = DateTime(2026, 12, 7, 9);
final _monday = CalendarDay(2026, 12, 7);

final _run = PlannedSession.ofActivity(
  id: 'run',
  day: _monday,
  minutes: 40,
  activity: const ActivityPlan(type: ActivityType.run),
);

/// Starting a planned session marks it with the workout; while a coach
/// manages the plan the planned sessions are theirs, so the workout is
/// logged without the mark the server would refuse.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = testDatabase();
    await PlannedSessionRepository(db).save(_run);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    container.listen(plannedWeekProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<String?> linked() async =>
      (await PlannedSessionRepository(db).week(_monday)).single.workoutId;

  test('the lifter planning their own week keeps the link', () async {
    await container.read(planManagerProvider.future);
    await container.read(plannerActionsProvider).link(_run, 'w1');
    expect(await linked(), 'w1');
  });

  test('a managed lifter leaves the coach\'s session as it is', () async {
    await SettingsRepository(db)
        .put(planManagerKey, const PlanManager(memberId: 'coach-1').toJson());
    await container.read(planManagerProvider.future);
    await container.read(plannerActionsProvider).link(_run, 'w1');
    expect(await linked(), isNull);
  });
}
