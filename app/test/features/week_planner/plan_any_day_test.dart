import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';

import '../../support/activity_sheet.dart';
import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Today in these tests: Saturday 5 December 2026 ([trainingNow]).
CalendarDay _day(int day) => CalendarDay(2026, 12, day);

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Closes the sheet on top by tapping above it.
Future<void> _close(WidgetTester tester) async {
  await tester.tapAt(const Offset(10, 10));
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;
  late PlannedSessionRepository plans;

  setUp(() async {
    db = testDatabase();
    plans = PlannedSessionRepository(db);
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym, bigGym], active: bigGym);
    await SettingsRepository(db)
        .put(PlannerSettings.settingsKey, const PlannerSettings().toJson());
  });
  tearDown(() => db.close());

  Future<void> openWeek(WidgetTester tester) async {
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
  }

  testWidgets('a day gone plans the next one of its weekday, every week', (
    tester,
  ) async {
    await openWeek(tester);
    // Wednesday 2 Dec is over: nothing to plan on it, the next one is
    // offered.
    await _tap(tester, 'wp_day_${_day(2).toIso()}');
    expect(find.text('Plan Wednesday 9 Dec'), findsOneWidget);
    await _tap(tester, 'wp_plan_day');
    expect(_key('act_sheet'), findsOneWidget);
    expect(find.text('Just this day'), findsOneWidget);
    await _tap(tester, 'act_weekly');
    expect(find.text('Every Wednesday'), findsOneWidget);
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    final templates = await plans.templates();
    expect(templates.single.day, _day(9));
    // Laid out in each week to come, one rule kept.
    expect((await plans.week(_day(16))).single.day, _day(16));
    expect((await plans.week(_day(30))).single.day, _day(30));
    expect(await plans.allRows(), hasLength(1));

    // Next week shows it.
    await _close(tester);
    await _tap(tester, 'wp_week_next');
    expect(find.text('Next week'), findsOneWidget);
    expect(_key('wp_item_${templates.single.id}@2026-12-09'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('next Tuesday is planned once from next week, and a Tuesday '
      'further out from its own week', (tester) async {
    await openWeek(tester);
    await _tap(tester, 'wp_week_next');
    await _tap(tester, 'wp_day_${_day(8).toIso()}');
    expect(find.text('Plan this day'), findsOneWidget);
    await _tap(tester, 'wp_plan_day');
    await pickActivity(tester, 'Ride outside');
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final ride = (await plans.week(_day(8))).single;
    expect(ride.day, _day(8));
    expect(ride.activity!.type, ActivityType.ride);
    expect(ride.isSeries, isFalse);
    expect(await plans.week(_day(15)), isEmpty, reason: 'just this day');
    await _close(tester);

    // The week after: 14 – 20 Dec, beyond the sheet's usual eight days.
    await _tap(tester, 'wp_week_next');
    expect(find.text('14 – 20 Dec'), findsWidgets);
    await _tap(tester, 'wp_day_${_day(15).toIso()}');
    await _tap(tester, 'wp_plan_day');
    expect(find.text('Tuesday 15 December'), findsOneWidget);
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect((await plans.week(_day(15))).single.day, _day(15));
    await _close(tester);

    // And back.
    await _tap(tester, 'wp_week_now');
    expect(find.text('This week'), findsWidgets);
    expect(_key('wp_week_now'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('one week of a series is removed alone, then it stops from a '
      'later week on', (tester) async {
    await plans.save(
      PlannedSession.ofActivity(
        id: 'ride',
        day: _day(9),
        minutes: 90,
        activity: const ActivityPlan(
          type: ActivityType.ride,
          repeat: ActivityRepeat(),
        ),
      ),
    );
    await openWeek(tester);
    await _tap(tester, 'wp_week_next');
    await _tap(tester, 'wp_day_${_day(9).toIso()}');
    await _tap(tester, 'wp_edit_ride@2026-12-09');
    await reveal(tester, _key('act_remove'));
    expect(find.text('Remove just this one'), findsOneWidget);
    await _tap(tester, 'act_remove');
    await _close(tester);
    expect((await plans.week(_day(9))).single.isSkipped, isTrue);
    expect((await plans.week(_day(16))).single.isSkipped, isFalse);

    await _tap(tester, 'wp_week_next');
    await _tap(tester, 'wp_day_${_day(16).toIso()}');
    await _tap(tester, 'wp_edit_ride@2026-12-16');
    await reveal(tester, _key('act_remove_series'));
    expect(find.text('Remove this and all following'), findsOneWidget);
    await _tap(tester, 'act_remove_series');
    await _close(tester);
    expect(await plans.week(_day(16)), isEmpty);
    expect(await plans.week(_day(23)), isEmpty);
    expect((await plans.week(_day(9))).single.isSkipped, isTrue);
    await closeApp(tester);
  });

  testWidgets('lifting is planned as one of the routines', (tester) async {
    await RoutineRepository(db).save(
      const Routine(id: 'r.bench', name: 'Bench day'),
      at: DateTime(2026, 12, 1),
    );
    await openWeek(tester);
    await _tap(tester, 'wp_day_${_day(6).toIso()}');
    await _tap(tester, 'wp_plan_day');
    await pickActivity(tester, 'Strength session');
    expect(find.text('Free workout'), findsOneWidget);
    await _tap(tester, 'act_lifting');
    await tester.tap(find.text('Bench day').last);
    await tester.pumpAndSettle();
    await _tap(tester, 'act_save');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    final lifting = (await plans.week(_day(6))).single;
    expect(lifting.kind, PlannedKind.strength);
    expect(lifting.strength?.source, StrengthSource.routine);
    expect(lifting.strength?.routineId, 'r.bench');
    expect(lifting.title, 'Bench day');
    expect(find.text('Bench day'), findsWidgets);
    await closeApp(tester);
  });
}
