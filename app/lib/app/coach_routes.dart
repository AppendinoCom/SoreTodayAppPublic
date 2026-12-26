import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/coaching/clients/client_detail_page.dart';
import '../features/coaching/clients/client_plan_page.dart';
import '../features/coaching/clients/client_program_page.dart';
import '../features/coaching/clients/client_workout_page.dart';
import '../features/coaching/clients/coach_clients_page.dart';
import '../features/coaching/clients/coach_invites_page.dart';
import '../features/coaching/clients/coach_notifications_page.dart';
import '../features/coaching/clients/give_plan_page.dart';
import 'routes.dart';

/// The coach's side (docs/adr/0005-coach-features.md): clients, a
/// client's page, workouts and plan, notifications, invites and giving a
/// plan. Every page opens over the tabs.
GoRoute coachClientsRoutes(GlobalKey<NavigatorState> rootKey) => GoRoute(
  path: coachClientsRoute,
  parentNavigatorKey: rootKey,
  builder: (context, state) => const CoachClientsPage(),
  routes: [
    GoRoute(
      path: 'notifications',
      parentNavigatorKey: rootKey,
      builder: (context, state) => const CoachNotificationsPage(),
    ),
    GoRoute(
      path: 'invite',
      parentNavigatorKey: rootKey,
      builder: (context, state) => const CoachInvitesPage(),
    ),
    GoRoute(
      path: 'give',
      parentNavigatorKey: rootKey,
      builder: (context, state) =>
          GivePlanPage(clientId: state.uri.queryParameters['client']),
    ),
    GoRoute(
      path: ':id',
      parentNavigatorKey: rootKey,
      builder: (context, state) =>
          ClientDetailPage(clientId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'workouts/:workout',
          parentNavigatorKey: rootKey,
          builder: (context, state) => ClientWorkoutPage(
            clientId: state.pathParameters['id']!,
            workoutId: state.pathParameters['workout']!,
          ),
        ),
        GoRoute(
          path: 'plan',
          parentNavigatorKey: rootKey,
          builder: (context, state) =>
              ClientPlanPage(clientId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: ':program',
              parentNavigatorKey: rootKey,
              builder: (context, state) => ClientProgramPage(
                clientId: state.pathParameters['id']!,
                programId: state.pathParameters['program']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
