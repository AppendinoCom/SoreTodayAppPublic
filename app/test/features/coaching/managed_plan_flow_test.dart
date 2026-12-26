import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/account/plan_manager_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/coaching/plan_manager.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/features/program/templates/plan_card.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';

import '../../support/app_harness.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart' show openTab;
import '../../support/workouts_nav.dart';

const _coach = PlanManager(memberId: 'coach-1', displayName: 'Dana');
const _note = ValueKey('managed_plan_note');

/// The account of a build without accounts, whose syncs can say that the
/// server put plan rows back.
class _Account extends AccountController {
  @override
  AccountState build() => const AccountState();

  void reverted() =>
      state = state.copyWith(coachReverts: state.coachReverts + 1);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedFixture(db);
    await RoutineRepository(db).save(
      const Routine(id: 'r.bench', name: 'Bench day'),
      at: testNow,
    );
  });
  tearDown(() => db.close());

  Future<void> manage() =>
      SettingsRepository(db).put(planManagerKey, _coach.toJson());

  testWidgets('routines say who manages the plan and offer no new ones', (
    tester,
  ) async {
    await manage();
    await pumpApp(tester, db);
    await openRoutinesPage(tester);

    expect(find.byKey(_note), findsOneWidget);
    expect(find.text('Dana manages your plan'), findsOneWidget);
    expect(find.text('Bench day'), findsWidgets);
    expect(find.text('New routine'), findsNothing);
    expect(find.byKey(const ValueKey('routines.newFolder')), findsNothing);
  });

  testWidgets('a lifter without a coach edits routines as before', (
    tester,
  ) async {
    await pumpApp(tester, db);
    await openRoutinesPage(tester);

    expect(find.byKey(_note), findsNothing);
    expect(find.byKey(const ValueKey('routines.newFolder')), findsOneWidget);
  });

  testWidgets('the editor of a managed routine says only the coach changes '
      'it', (tester) async {
    await manage();
    await pumpApp(tester, db);
    await goTo(tester, routineEditorRoute('r.bench'));

    expect(find.byKey(_note), findsOneWidget);
    expect(find.text('Only your coach can change this'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('the program library offers no new or built-in programs', (
    tester,
  ) async {
    await manage();
    await pumpApp(tester, db);
    await goTo(tester, programLibraryRoute);

    expect(find.byKey(_note), findsOneWidget);
    expect(find.text('New program'), findsNothing);
  });

  testWidgets('the ready-made plans are the coach\'s to give', (tester) async {
    await manage();
    await pumpApp(tester, db);
    await openTab(tester, 'Workouts');
    expect(find.byKey(const ValueKey('wk_ready_made')), findsNothing);
    await goTo(tester, templatesRoute);
    expect(find.byKey(_note), findsOneWidget);
    expect(find.byType(PlanCard), findsNothing);

    await goTo(tester, workoutsSearchRoute);
    await tester.enterText(
      find.byKey(const ValueKey('wk_search_field')),
      'powerbuilding',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches “powerbuilding”'), findsOneWidget);
  });

  testWidgets('the week planner shows the week without planning it', (
    tester,
  ) async {
    await manage();
    await pumpApp(tester, db);
    await goTo(tester, plannedWeekRoute);

    expect(find.byKey(const ValueKey('wp_welcome')), findsNothing);
    expect(find.byKey(_note), findsOneWidget);
    expect(find.byKey(const ValueKey('wp_settings')), findsNothing);
    expect(find.byKey(const ValueKey('wp_accept')), findsNothing);
    expect(find.byKey(const ValueKey('wp_add_activity')), findsNothing);
  });

  testWidgets('a change the server put back is told once, naming the coach', (
    tester,
  ) async {
    await manage();
    final account = _Account();
    await pumpApp(
      tester,
      db,
      overrides: [accountControllerProvider.overrideWith(() => account)],
    );

    account.reverted();
    await tester.pump();
    expect(
      find.text('Change not kept: Dana manages your plan'),
      findsOneWidget,
    );
  });
}
