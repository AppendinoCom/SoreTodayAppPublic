import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/builtin/program_categories.dart' show ProgramType;
import '../domain/generator/workout_focus.dart';
import '../domain/settings/app_prefs.dart';
import '../domain/stats/progress_layout.dart';
import '../domain/week_plan/calendar_day.dart';
import '../data/prefs_provider.dart';
import '../features/body_weight/body_screen.dart';
import '../features/cardio/cardio.dart';
import '../features/common/keep_screen_awake.dart';
import '../features/exercises/exercise_detail_screen.dart';
import '../features/exercises/exercise_picker_screen.dart';
import '../features/exercises/exercises_screen.dart';
import '../features/generate/generate_screen.dart';
import '../features/generate/profile/training_profile_screen.dart';
import '../features/gyms/gym_editor_screen.dart';
import '../features/gyms/gyms_screen.dart';
import '../features/history/history_workout_screen.dart';
import '../features/history/insights/activity_screen.dart';
import '../features/history/insights/muscle_volume_screen.dart';
import '../features/onboarding/onboarding.dart';
import '../features/program/analysis/analysis_screen.dart';
import '../features/program/analysis/analysis_subject.dart';
import '../features/program/editor/day_editor_screen.dart';
import '../features/program/editor/program_editor_screen.dart';
import '../features/program/program_day_screen.dart';
import '../features/program/library/library_pages.dart';
import '../features/program/library/workouts_search_screen.dart';
import '../features/program/program_library_screen.dart';
import '../features/program/program_screen.dart';
import '../features/progress/overview/group_pages.dart';
import '../features/progress/records/records_page.dart';
import '../features/progress/progress_screen.dart';
import '../features/program/routines/routine_editor_screen.dart';
import '../features/program/templates/plan_picker_page.dart';
import '../features/recovery/recovery_screen.dart';
import '../features/coaching/coach_page.dart';
import 'coach_routes.dart';
import '../features/coaching/invite_page.dart';
import '../features/settings/account/server_page.dart';
import '../features/settings/foreign_import/foreign_import_screen.dart';
import '../features/settings/plates_page.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/heart_rate_section.dart' show HeartZonesPage;
import '../features/settings/wellness/wellness_settings_page.dart';
import '../features/shell/home_shell.dart';
import '../features/shell/shell_modals.dart';
import '../features/today/today_screen.dart';
import '../features/week_plan/week_plan_screen.dart';
import '../features/week_planner/week_planner.dart';
import '../features/wellness/wellness.dart';
import '../domain/wellness/biomarkers.dart' show Biomarker;
import '../features/workout/cardio/open_live_on_start.dart';
import '../features/workout/workout_finished_bar.dart';
import '../features/workout/workout_screen.dart';
import '../domain/export/share_link.dart';
import '../features/program/sharing/my_links_page.dart';
import '../features/program/sharing/shared_link_page.dart';
import 'focus_routes.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Old paths of screens that moved, and where they lead now. The Wellness
/// tab leads to Today while Wellness is off ([wellnessOn]).
String? _moved(GoRouterState state, {required bool wellnessOn}) {
  final uri = state.uri;
  if (!wellnessOn && uri.path.startsWith(wellnessRoute)) return todayRoute;
  if (uri.path == workoutsRoute && uri.queryParameters.containsKey('part')) {
    return workoutsPartTarget(uri.queryParameters['part']);
  }
  return switch (uri.path) {
    '/history' => historyRoute,
    '/history/activity' => activityRoute,
    '/history/muscles' => muscleVolumeRoute,
    '/profile' => profileRoute,
    '/workouts' => workoutsRoute,
    _ => null,
  };
}

/// Five tabs in a shell, each with its own stack: Today, Workouts,
/// Progress, Wellness (shown while Wellness is on) and Profile; Wellness
/// focus shows three and sends links into the hidden surfaces to Today
/// (`focusRedirect`). The
/// exercise library opens over them. A workout, a day's plan, a past
/// workout, an exercise and the editors of a program and a routine cover
/// the whole screen and open from any tab. A feature adds further
/// sub-pages under its own branch.
final routerProvider = Provider<GoRouter>((ref) {
  final modals = ShellModals();
  ref.onDispose(modals.dispose);
  return GoRouter(
    navigatorKey: _rootKey,
    redirect: (context, state) {
      final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
      return focusRedirect(prefs.focus, state.uri.path) ??
          _moved(state, wellnessOn: prefs.wellnessActive);
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          navigationShell: shell,
          modals: modals,
          onTodayPage: state.uri.path == todayRoute,
        ),
        branches: [
          StatefulShellBranch(
            observers: [modals.observer()],
            routes: [
              GoRoute(
                path: todayRoute,
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [modals.observer()],
            routes: [
              GoRoute(
                path: workoutsRoute,
                builder: (context, state) => const ProgramScreen(),
                routes: [
                  GoRoute(
                    path: 'library',
                    builder: (context, state) => const ProgramLibraryScreen(),
                  ),
                  GoRoute(
                    path: 'run',
                    builder: (context, state) => const ProgramPage(),
                  ),
                  GoRoute(
                    path: 'routines',
                    builder: (context, state) =>
                        RoutinesPage(at: state.uri.queryParameters['at']),
                  ),
                  GoRoute(
                    path: 'templates',
                    builder: (context, state) => PlanPickerPage(
                      type: ProgramType.values
                          .asNameMap()[state.uri.queryParameters['type']],
                    ),
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const WorkoutsSearchScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [modals.observer()],
            routes: [
              GoRoute(
                path: progressRoute,
                builder: (context, state) => ProgressScreen(
                  view: state.uri.queryParameters['view'] == 'history'
                      ? ProgressView.history
                      : ProgressView.overview,
                ),
                routes: [
                  for (final group in ProgressGroup.values)
                    GoRoute(
                      path: group.name,
                      builder: (context, state) =>
                          ProgressGroupPage(group: group),
                    ),
                  GoRoute(
                    path: 'records',
                    builder: (context, state) => const RecordsPage(),
                  ),
                  GoRoute(
                    path: 'activity',
                    builder: (context, state) => const ActivityScreen(),
                  ),
                  GoRoute(
                    path: 'muscles',
                    builder: (context, state) => const MuscleVolumeScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [modals.observer()],
            routes: [
              GoRoute(
                path: wellnessRoute,
                builder: (context, state) => const WellnessScreen(),
                routes: [
                  GoRoute(
                    path: 'strain',
                    builder: (context, state) => const StrainLoadScreen(),
                  ),
                  GoRoute(
                    path: 'sleep',
                    builder: (context, state) => const SleepScreen(),
                  ),
                  GoRoute(
                    path: 'readiness',
                    builder: (context, state) => const ReadinessScreen(),
                  ),
                  GoRoute(
                    path: 'marker/:name',
                    builder: (context, state) => MarkerScreen(
                      marker: Biomarker.values.byName(
                        state.pathParameters['name']!,
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'age',
                    builder: (context, state) => const BiologicalAgeScreen(),
                  ),
                  GoRoute(
                    path: 'day/:date',
                    builder: (context, state) => WellnessDayScreen(
                      day: CalendarDay.parse(state.pathParameters['date']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [modals.observer()],
            routes: [
              GoRoute(
                path: profileRoute,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'wellness',
                    builder: (context, state) => const WellnessSettingsPage(),
                  ),
                  GoRoute(
                    path: 'heart-zones',
                    builder: (context, state) => const HeartZonesPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Full-screen routes above the shell.
      GoRoute(
        path: '/workout/:id',
        parentNavigatorKey: _rootKey,
        // The screen stays on while the lifter trains, unless they say no.
        builder: (context, state) => KeepScreenAwake(
          child: EditOnOpen(
            workoutId: state.pathParameters['id']!,
            isEditing: state.uri.queryParameters['edit'] == '1',
            child: OpenLiveOnStart(
              workoutId: state.pathParameters['id']!,
              isOn: state.uri.queryParameters['live'] == '1',
              child: WorkoutScreen(workoutId: state.pathParameters['id']!),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/day/:week/:dayId',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => ProgramDayScreen(
          weekNumber: int.parse(state.pathParameters['week']!),
          dayId: state.pathParameters['dayId']!,
        ),
      ),
      GoRoute(
        path: '/past-workout/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            HistoryWorkoutScreen(workoutId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/exercise/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ExerciseDetailScreen(exerciseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/edit-program/:programId',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ProgramEditorScreen(programId: state.pathParameters['programId']!),
      ),
      GoRoute(
        path: '/edit-program/:programId/day/:week/:dayId',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => DayEditorScreen(
          programId: state.pathParameters['programId']!,
          weekNumber: int.parse(state.pathParameters['week']!),
          dayId: state.pathParameters['dayId']!,
          isNested: state.uri.queryParameters['nested'] == '1',
        ),
      ),
      GoRoute(
        path: '/edit-routine',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RoutineEditorScreen(),
      ),
      GoRoute(
        path: '/edit-routine/:routineId',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            RoutineEditorScreen(routineId: state.pathParameters['routineId']),
      ),
      GoRoute(
        path: exercisePickerRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            ExercisePickerScreen(muscle: state.uri.queryParameters['muscle']),
      ),
      GoRoute(
        path: gymsRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const GymsScreen(),
      ),
      GoRoute(
        path: '/gyms/new',
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const GymEditorScreen(),
      ),
      GoRoute(
        path: '/gyms/edit/:id',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            GymEditorScreen(gymId: state.pathParameters['id']),
      ),
      GoRoute(
        path: exercisesRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ExercisesScreen(),
      ),
      GoRoute(
        path: wellnessGuideRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const WellnessGuideScreen(),
      ),
      GoRoute(
        path: recoveryRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const RecoveryScreen(),
      ),
      GoRoute(
        path: generateRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => GenerateScreen(
          focus: WorkoutFocus.values
              .where((f) => f.name == state.uri.queryParameters['focus'])
              .firstOrNull,
          showNext: state.uri.queryParameters['next'] == '1',
        ),
      ),
      GoRoute(
        path: plannedWeekRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const PlannedWeekScreen(),
      ),
      GoRoute(
        path: trainingProfileRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const TrainingProfileScreen(),
      ),
      GoRoute(
        path: platesSettingsRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const PlatesPage(),
      ),
      GoRoute(
        path: planAnalysisRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            PlanAnalysisScreen(subject: state.extra! as AnalysisSubject),
      ),
      GoRoute(
        path: weekPlanRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const WeekPlanScreen(),
      ),
      GoRoute(
        path: bodyWeightRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const BodyScreen(),
      ),
      GoRoute(
        path: myLinksRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const MyLinksPage(),
      ),
      GoRoute(
        path: coachRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const CoachPage(),
      ),
      coachClientsRoutes(_rootKey),
      GoRoute(
        path: '/invite',
        parentNavigatorKey: _rootKey,
        builder: (context, state) =>
            InvitePage(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: '/plan-link',
        parentNavigatorKey: _rootKey,
        builder: (context, state) {
          final link = parseShareLink(state.uri.queryParameters['link'] ?? '');
          return SharedLinkPage(link: link);
        },
      ),
      GoRoute(
        path: serverRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ServerPage(),
      ),
      GoRoute(
        path: cardioRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const CardioScreen(),
      ),
      GoRoute(
        path: cardioChooseRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ActivityChoiceScreen(),
      ),
      GoRoute(
        path: cardioProgressRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const CardioProgressScreen(),
      ),
      GoRoute(
        path: onboardingRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: importSourcesRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const ImportSourcesScreen(),
      ),
      GoRoute(
        path: foreignImportRoute,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => ForeignImportScreen(
          showsResult: state.uri.queryParameters['result'] != 'inline',
        ),
      ),
    ],
  );
});
