import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/coaching/coach_clients_providers.dart';
import 'package:soretoday/data/coaching/coach_more_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/app_harness.dart';
import '../../support/coach_fixtures.dart';
import '../../support/coach_more_fixtures.dart';
import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeCoachClientsApi clients;
  late FakeCoachPeopleApi people;
  late FakeClientPlanApi plans;
  late List<String> log;
  setUp(() {
    db = testDatabase();
    log = [];
    clients = FakeCoachClientsApi();
    people = FakeCoachPeopleApi(log);
    plans = FakeClientPlanApi(log);
  });
  tearDown(() => db.close());

  Future<GoRouter> open(WidgetTester tester, String route) async {
    await pumpApp(
      tester,
      db,
      overrides: [
        coachClientsApiProvider.overrideWithValue(clients),
        coachPeopleApiProvider.overrideWithValue(people),
        clientPlanApiProvider.overrideWithValue(plans),
      ],
    );
    final router = GoRouter.of(tester.element(find.byType(FloatingTabBar)));
    // The client pages read the overview the clients list loads.
    router.push(coachClientsRoute);
    await tester.pumpAndSettle();
    if (route != coachClientsRoute) {
      router.push(route);
      await tester.pumpAndSettle();
    }
    return router;
  }

  Future<void> scrollTo(WidgetTester tester, String page, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.descendant(
        of: find.byKey(ValueKey(page)),
        matching: find.byType(Scrollable),
      ),
    );
    // In the middle: the glass bars cover the edges.
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  group('notifications', () {
    testWidgets('lists them with the requests on either side', (tester) async {
      await open(tester, coachNotificationsRoute);
      expect(find.text('Head Coach wants to coach you'), findsOneWidget);
      expect(find.text('Waiting for NEWL-IFT2 to answer'), findsOneWidget);
      expect(
        find.text('Sam Client finished Squat & Press with 2 records'),
        findsOneWidget,
      );
      expect(find.text('Sam Client missed Hinge & Pull'), findsOneWidget);
      expect(find.text('Planned Wed, Dec 2'), findsOneWidget);
      expect(find.text('RILE-Y234 joined as your client'), findsOneWidget);
    });

    testWidgets('a request is accepted, declined or withdrawn', (tester) async {
      await open(tester, coachNotificationsRoute);
      await tapKey(tester, 'coach_accept_rel-in');
      await tapKey(tester, 'coach_decline_rel-in');
      await tapKey(tester, 'coach_withdraw_rel-out');
      expect(log, ['accept rel-in', 'decline rel-in', 'end rel-out']);
    });

    testWidgets('all are marked read; one opens its workout', (tester) async {
      await open(tester, coachNotificationsRoute);
      await tapKey(tester, 'coach_read_all');
      await tapKey(
        tester,
        'coach_notification_10000000-0000-4000-8000-000000000001',
      );
      expect(log, ['read all', 'read 10000000-0000-4000-8000-000000000001']);
      expect(find.byKey(const ValueKey('client_workout_page')), findsOneWidget);
    });

    testWidgets('the Clients page shows how many wait unread', (tester) async {
      await open(tester, coachClientsRoute);
      final badge = find.descendant(
        of: find.byKey(const ValueKey('coach_notifications_open')),
        matching: find.text('2'),
      );
      expect(badge, findsOneWidget);
    });
  });

  group('a client', () {
    testWidgets('a workout reads with its sets, records and note', (
      tester,
    ) async {
      await open(tester, coachClientWorkoutRoute(samId, 'w-1'));
      expect(find.text('Felt strong, knee fine.'), findsOneWidget);
      expect(find.text('1 record'), findsOneWidget);
      expect(find.text('Heaviest weight'), findsOneWidget);
      expect(find.text('60 kg × 5'), findsOneWidget);
      expect(find.text('90 kg × 5'), findsOneWidget);
      expect(find.text('RIR 1'), findsOneWidget);
      expect(find.text('W'), findsOneWidget);
    });

    testWidgets('a workout of the week opens read only', (tester) async {
      await open(tester, coachClientRoute(samId));
      final workout = find.byKey(const ValueKey('client_workout_w-1'));
      await scrollTo(tester, 'client_detail_page', workout);
      await tester.tap(workout);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('client_workout_page')), findsOneWidget);
    });

    testWidgets('a day trained today shows what was done, not the plan too', (
      tester,
    ) async {
      clients.calendarAnswer = () => {
        ...calendarJson(),
        'workouts': [
          {
            'id': 'w-today',
            'title': 'Arms',
            'day': '2026-12-05',
            'started_at': '2026-12-05T07:00:00.000Z',
            'finished': true,
          },
        ],
        'planned': [
          for (final id in ['p-sat', 'p-sun'])
            {
              'id': id,
              'day': id == 'p-sat' ? '2026-12-05' : '2026-12-06',
              'kind': 'strength',
              'sort_order': 0,
              'document': {'title': 'Arms'},
            },
        ],
      };
      await open(tester, coachClientRoute(samId));
      final done = find.byKey(const ValueKey('client_workout_w-today'));
      await scrollTo(tester, 'client_detail_page', done);
      expect(done, findsOneWidget);
      expect(find.byKey(const ValueKey('client_planned_p-sat')), findsNothing);
      expect(
        find.byKey(const ValueKey('client_planned_p-sun')),
        findsOneWidget,
      );
    });

    testWidgets('the month shows days to open, with a note to write', (
      tester,
    ) async {
      await open(tester, coachClientRoute(samId));
      await scrollTo(
        tester,
        'client_detail_page',
        find.byKey(const ValueKey('client_calendar_view')),
      );
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      final wednesday = find.byKey(const ValueKey('client_month_2026-12-02'));
      await scrollTo(tester, 'client_detail_page', wednesday);
      await tester.tap(wednesday);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('client_day_sheet')), findsOneWidget);
      expect(find.text('Hinge & Pull · Missed'), findsOneWidget);
      await tapKey(tester, 'client_day_note');
      await tester.enterText(find.byType(TextField).last, 'Make it up Friday');
      await tester.pumpAndSettle();
      await tapKey(tester, 'coach_note_save');
      expect(clients.writes, ['day $samId 2026-12-02 Make it up Friday']);
    });

    testWidgets('a session is planned from a routine of the client', (
      tester,
    ) async {
      await open(tester, coachClientRoute(samId));
      final plan = find.byKey(const ValueKey('client_plan_2026-12-05'));
      await scrollTo(tester, 'client_detail_page', plan);
      await tester.tap(plan);
      await tester.pumpAndSettle();
      await tapKey(tester, 'planned_option_r-a');
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('planned_minutes')),
          matching: find.byType(TextField),
        ),
        '45',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'planned_save');
      expect(log, [
        'plan $samId 2026-12-05 strength '
            '{title: Full Body A, minutes: 45, '
            'strength: {source: routine, routineId: r-a}}',
      ]);
    });

    testWidgets('a planned session is removed after asking', (tester) async {
      await open(tester, coachClientRoute(samId));
      final sunday = find.byKey(const ValueKey('client_planned_p-sun'));
      await scrollTo(tester, 'client_detail_page', sunday);
      await tester.tap(sunday);
      await tester.pumpAndSettle();
      await tapKey(tester, 'planned_remove');
      expect(find.text('Remove this session?'), findsOneWidget);
      expect(log, isEmpty);
      await tapKey(tester, 'planned_remove_confirm');
      expect(log, ['unplan $samId p-sun']);
    });

    testWidgets('coaching ends after asking', (tester) async {
      await open(tester, coachClientRoute(samId));
      final end = find.byKey(const ValueKey('client_end'));
      await scrollTo(tester, 'client_detail_page', end);
      await tester.tap(end);
      await tester.pumpAndSettle();
      await tapKey(tester, 'client_end_confirm');
      expect(log, ['end rel-$samId']);
    });
  });

  group('the plan of a client', () {
    testWidgets('the program they follow is paused and stopped', (
      tester,
    ) async {
      await open(tester, coachClientPlanRoute(samId));
      expect(find.byKey(const ValueKey('client_run_card')), findsOneWidget);
      await tapKey(tester, 'client_run_pause');
      await tapKey(tester, 'client_run_stop');
      expect(log, [
        'pause $samId coach.strength-block true',
        'stop $samId coach.strength-block',
      ]);
    });

    testWidgets('the program to start is picked from a list', (tester) async {
      await open(tester, coachClientPlanRoute(samId));
      final program = find.byKey(const ValueKey('client_run_program'));
      await scrollTo(tester, 'client_plan_page', program);
      expect(
        find.descendant(of: program, matching: find.text('Hypertrophy Base')),
        findsOneWidget,
      );
      await tester.tap(program);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Strength Block').last);
      await tester.pumpAndSettle();
      await scrollTo(
        tester,
        'client_plan_page',
        find.byKey(const ValueKey('client_run_start')),
      );
      await tapKey(tester, 'client_run_start');
      expect(log, ['start $samId coach.strength-block 2026-12-05 false']);
    });

    testWidgets('another program starts from week 1', (tester) async {
      await open(tester, coachClientPlanRoute(samId));
      await scrollTo(
        tester,
        'client_plan_page',
        find.byKey(const ValueKey('client_run_restart')),
      );
      await tapKey(tester, 'client_run_restart');
      await tapKey(tester, 'client_run_start');
      expect(log, ['start $samId coach.hypertrophy-base 2026-12-05 true']);
    });

    testWidgets('a routine reads with its exercises and is removed', (
      tester,
    ) async {
      await open(tester, coachClientPlanRoute(samId));
      final routine = find.byKey(const ValueKey('client_routine_r-home'));
      await scrollTo(tester, 'client_plan_page', routine);
      await tester.tap(routine);
      await tester.pumpAndSettle();
      expect(find.text('3 sets'), findsOneWidget);
      await tapKey(tester, 'client_routine_remove');
      await tapKey(tester, 'client_remove_confirm');
      expect(log, ['delete routine $samId r-home']);
    });

    testWidgets('a program reads with its days', (tester) async {
      await open(
        tester,
        coachClientProgramRoute(samId, 'coach.strength-block'),
      );
      expect(find.text('4 weeks · 2 days'), findsOneWidget);
      expect(find.text('Hinge & Pull'), findsOneWidget);
    });

    testWidgets('without a connection nothing is offered to change', (
      tester,
    ) async {
      plans.offline = true;
      await open(tester, coachClientPlanRoute(samId));
      expect(
        find.text(
          "Needs a connection. Your clients load from your account's server.",
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('client_run_pause')), findsNothing);
    });
  });

  testWidgets('a program of the coach goes to two clients', (tester) async {
    await ProgramRepository(db).save(
      const Program(id: 'coach.hypertrophy-base', name: 'Hypertrophy Base'),
    );
    await open(tester, coachGiveRoute(samId));
    await tapKey(tester, 'give_program_coach.hypertrophy-base');
    await tapKey(tester, 'give_client_$rileyId');
    await tapKey(tester, 'give_submit');
    expect(log, ['give {program: coach.hypertrophy-base} $samId,$rileyId']);
    expect(find.text('Given to 2 clients'), findsOneWidget);
    expect(find.byKey(const ValueKey('give_result_$rileyId')), findsOneWidget);
  });

  group('invites', () {
    testWidgets('a new link shows its QR code and address', (tester) async {
      await open(tester, coachInvitesRoute);
      expect(find.byKey(const ValueKey('coach_invite_inv-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('coach_invite_inv-old')), findsNothing);
      await tapKey(tester, 'coach_invite_make');
      expect(find.byKey(const ValueKey('coach_invite_qr')), findsOneWidget);
      expect(find.text('http://localhost:5173/invite/tok-new'), findsOneWidget);
      expect(find.text('Works once, until Dec 19, 2026.'), findsOneWidget);
      expect(log, ['invite']);
    });

    testWidgets('a link is revoked; a member is asked by id', (tester) async {
      await open(tester, coachInvitesRoute);
      await tapKey(tester, 'coach_invite_revoke_inv-1');
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('coach_member_id')),
          matching: find.byType(TextField),
        ),
        'NOPE-NOPE',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'coach_member_send');
      expect(find.text('No member has that ID'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('coach_member_id')),
          matching: find.byType(TextField),
        ),
        'ABCD-EFGH',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'coach_member_send');
      expect(log, ['revoke inv-1', 'request ABCD-EFGH']);
    });
  });
}
