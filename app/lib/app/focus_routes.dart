import '../domain/settings/app_focus.dart';
import 'routes.dart';

/// The paths of the workout surfaces, each with everything under it, that
/// Wellness focus hides (docs/APP_FOCUS.md parts 5 and 6): the Workouts and
/// Progress tabs, the workout and its editors, the library, gyms, plates,
/// plans, smart workouts, live cardio, the import from another app and the
/// heart rate zones. Body weight, recovery, a past workout and the
/// Wellness pages stay.
const wellnessFocusHiddenRoutes = [
  workoutsRoute,
  progressRoute,
  '/history',
  '/workouts',
  '/workout',
  '/day',
  '/edit-program',
  '/edit-routine',
  exercisePickerRoute,
  '/exercise',
  exercisesRoute,
  gymsRoute,
  generateRoute,
  plannedWeekRoute,
  trainingProfileRoute,
  platesSettingsRoute,
  planAnalysisRoute,
  weekPlanRoute,
  cardioRoute,
  importSourcesRoute,
  foreignImportRoute,
  heartZonesRoute,
];

/// Whether [path] is a surface [focus] hides.
bool hiddenInFocus(AppFocus focus, String path) =>
    focus == AppFocus.wellness &&
    wellnessFocusHiddenRoutes.any(
      (hidden) => path == hidden || path.startsWith('$hidden/'),
    );

/// Where a link to [path] leads in [focus]: Today for a hidden surface (a
/// deep link or a notification into it), otherwise `null` to open it.
String? focusRedirect(AppFocus focus, String path) =>
    hiddenInFocus(focus, path) ? todayRoute : null;

/// Where *Add birth year* leads in [focus]: the heart rate zones, which
/// Wellness focus hides, so there Profile, whose Body section holds the
/// birth year (docs/APP_FOCUS.md 5.2).
String birthYearRoute(AppFocus focus) =>
    focus == AppFocus.wellness ? profileRoute : heartZonesRoute;
