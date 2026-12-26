// Paths of the app's screens. Features navigate by these, never by each
// other's widgets.

import '../domain/week_plan/calendar_day.dart';

// The five tabs of the shell; move between them with `context.go`.
const todayRoute = '/';

/// Workouts: a library of what to train (quick starts, the program,
/// routines, plans to start from). Kept at its old path so links to it keep
/// working.
const workoutsRoute = '/program';
const progressRoute = '/progress';

/// Progress with [view] (`overview` or `history`) showing.
String progressViewRoute(String view) =>
    view == 'overview' ? progressRoute : '$progressRoute?view=$view';

/// The workouts that set a record.
const recordsRoute = '$progressRoute/records';

/// Wellness: Strain, training load, muscle recovery and the body's signals
/// (docs/WELLNESS.md §5). A tab only while Wellness is on.
const wellnessRoute = '/wellness';

/// Profile: the lifter's training profile, gyms, account, data and
/// settings. Kept at its old path so links to it keep working.
const profileRoute = '/settings';

/// An old link to a part of the Workouts tab (`program`, `routines`,
/// `templates` or `history`); it leads to where that part lives now (see
/// [workoutsPartTarget]).
String workoutsPartRoute(String part) => '$workoutsRoute?part=$part';

/// Where an old link to [part] of the Workouts tab leads: the program page,
/// the routines, the templates, or the history under Progress. Anything
/// else is the Workouts tab itself.
String workoutsPartTarget(String? part) => switch (part) {
  'program' => programRoute,
  'routines' => routinesRoute,
  'templates' => templatesRoute,
  'history' => historyRoute,
  _ => workoutsRoute,
};

/// The log of past workouts, under Progress. `/history` and the old
/// Workouts `?part=history` still lead there.
const historyRoute = '$progressRoute?view=history';

// Sub-pages of a tab; open them with `context.push`.

/// The programs on the device: switch, import, delete.
const programLibraryRoute = '/program/library';

/// The program the lifter follows: its weeks and days, with the actions to
/// edit and manage it; without one, an invitation to pick one.
const programRoute = '$workoutsRoute/run';

/// All of the lifter's routines, in their folders.
const routinesRoute = '$workoutsRoute/routines';

/// [routinesRoute] scrolled to the folder or routine [id].
String routinesRouteAt(String id) =>
    '$routinesRoute?at=${Uri.encodeQueryComponent(id)}';

/// The programs and routines that come with the app, to pick one from.
const templatesRoute = '$workoutsRoute/templates';

/// [templatesRoute] with only the routines showing, until the lifter
/// clears that.
const routineTemplatesRoute = '$templatesRoute?type=routines';

/// Finds a routine or a program, the lifter's or a ready-made one, by name.
const workoutsSearchRoute = '$workoutsRoute/search';

/// A year of training days, under Progress.
const activityRoute = '/progress/activity';

/// Sets per muscle for a period, under Progress.
const muscleVolumeRoute = '/progress/muscles';

// Full-screen routes above the shell; open them with `context.push` from
// any tab.
String workoutRoute(String workoutId) => '/workout/$workoutId';

/// A cardio workout just started, opened on its live view.
String workoutLiveRoute(String workoutId) => '/workout/$workoutId?live=1';

/// A finished workout opened to correct it (see `WorkoutView.isEditing`).
String workoutEditRoute(String workoutId) => '/workout/$workoutId?edit=1';

/// The plan of one day of the active run, looked at without training it.
String programDayRoute(int weekNumber, String dayId) =>
    '/day/$weekNumber/${Uri.encodeComponent(dayId)}';

/// A past workout, read-only.
String historyWorkoutRoute(String workoutId) => '/past-workout/$workoutId';

String exerciseRoute(String exerciseId) =>
    '/exercise/${Uri.encodeComponent(exerciseId)}';

/// Picks an exercise: `context.push<String>(exercisePickerRoute)` gives
/// the id of the one chosen, or `null`.
const exercisePickerRoute = '/pick-exercise';

/// The picker of [exercisePickerRoute] filtered to [muscle] to begin
/// with, as for a replacement of an exercise of that muscle.
String exercisePickerFor({String? muscle}) => muscle == null
    ? exercisePickerRoute
    : '$exercisePickerRoute?muscle=${Uri.encodeQueryComponent(muscle)}';

/// The editor of a stored program: its name, days, weeks and schedule.
String programEditorRoute(String programId) =>
    '/edit-program/${Uri.encodeComponent(programId)}';

/// The editor of one day of a stored program as it reads in a week. Opened
/// on its own it saves what the lifter did; [inProgramEditor] hands the
/// day back to the program editor underneath, which saves everything.
String dayEditorRoute(
  String programId,
  int weekNumber,
  String dayId, {
  bool inProgramEditor = false,
}) =>
    '${programEditorRoute(programId)}/day/$weekNumber/'
    '${Uri.encodeComponent(dayId)}${inProgramEditor ? '?nested=1' : ''}';

/// The editor of a routine of the lifter's own; without an id it makes a
/// new one.
String routineEditorRoute([String? routineId]) => routineId == null
    ? '/edit-routine'
    : '/edit-routine/${Uri.encodeComponent(routineId)}';

/// The lifter's gyms: which one they train at, add, edit, delete.
const gymsRoute = '/gyms';

/// The editor of a gym; without an id it makes a new one.
String gymEditorRoute([String? gymId]) =>
    gymId == null ? '/gyms/new' : '/gyms/edit/${Uri.encodeComponent(gymId)}';

/// The exercise library: every exercise, the lifter's own, their videos.
/// Opened from Profile and from Progress; once a tab of its own.
const exercisesRoute = '/exercises';

/// Today's sessions in load points, the training load and its six weeks,
/// under the Wellness tab.
const strainLoadRoute = '$wellnessRoute/strain';

/// The Sleep page of the day the Wellness tab shows: its score and
/// contributors, stages, 14 nights, the sleep bank and sleep needed.
const sleepRoute = '$wellnessRoute/sleep';

/// The Readiness page of the day the Wellness tab shows: the score, its
/// parts, the warnings and 30 days.
const readinessRoute = '$wellnessRoute/readiness';

/// The trend page of one biomarker (docs/WELLNESS.md part 8), by the
/// name of its `Biomarker`.
String markerRoute(Enum marker) => '$wellnessRoute/marker/${marker.name}';

/// The Biological age page of the day the Wellness tab shows (part 9).
const biologicalAgeRoute = '$wellnessRoute/age';

/// The heart rate zones and what they come from, the birth year among
/// them, under Profile.
const heartZonesRoute = '$profileRoute/heart-zones';

/// Everything about Wellness: its switch, the connections, the cards and
/// the data, under Profile.
const wellnessSettingsRoute = '$profileRoute/wellness';

/// The Wellness guide on its own page (docs/WELLNESS.md §10.2). Not under
/// `/wellness`, which leads to Today while Wellness is off.
const wellnessGuideRoute = '/setup-wellness';

/// The recovery map: how fresh every muscle is.
const recoveryRoute = '/recovery';

/// A workout generated for today, to change and start.
const generateRoute = '/generate';

/// The Smart workout showing the proposal for the next lifting day once
/// today is covered.
const generateNextRoute = '$generateRoute?next=1';

/// The lifter's goal, experience and exercise preferences.
const trainingProfileRoute = '/training-profile';

/// The bars and plates the plates calculator counts with, from Settings or
/// from the calculator itself.
const platesSettingsRoute = '/plates';

/// The lifter's standing week: a routine for each training day.
const weekPlanRoute = '/week-plan';

/// A plan checked against the lifter's goal: a program, the standing week
/// or one routine, given as the route's `extra` (an `AnalysisSubject`).
const planAnalysisRoute = '/plan-analysis';

/// The whole week planned: lifting, cardio and rest days.
const plannedWeekRoute = '/week-planner';

/// Cardio: today's suggested session, the week's plan and its progress.
const cardioRoute = '/cardio';

/// Cardio over time: weekly time and distance, paces, best efforts.
const cardioProgressRoute = '/cardio/progress';

/// Cardio on an activity of the lifter's choice, with or without a goal.
const cardioChooseRoute = '/cardio/choose';

/// The lifter's body: weigh-ins, chart and goal; measurements; progress
/// photos.
const bodyWeightRoute = '/body-weight';

/// What a file of another app (Hevy, Strong, FitNotes, Fitbod) brings,
/// before it is saved. Opened by Settings once the file is read.
const foreignImportRoute = '/import-history';

/// The lifter's public links to their plans (ADR 0004).
const myLinksRoute = '/links';

/// A plan someone shared, by the address of its web page.
String sharedPlanRoute(String page) =>
    '/plan-link?link=${Uri.encodeQueryComponent(page)}';

/// Settings, Account: where the lifter's data lives (ADR 0003).
const serverRoute = '/server';

/// The first start: welcome, a few questions, the lifter's history and
/// how to begin. Opens on its own once on a new device.
const onboardingRoute = '/welcome';

/// Brings the lifter's history from Hevy, Strong, FitNotes, Fitbod or the
/// old SoreToday app: which app, how to get its file, then the import.
const importSourcesRoute = '/import';

/// A past day on the Wellness tab of Wellness focus (docs/APP_FOCUS.md
/// W2): its dials, check-in, sleep and activity.
String wellnessDayRoute(CalendarDay day) => '$wellnessRoute/day/${day.toIso()}';

/// The lifter's coach: who it is, today's note, ending the link
/// (docs/adr/0005-coach-features.md). From Settings, Account.
const coachRoute = '/coach';

/// The coach's clients and what they did lately (docs/adr/0005-coach-features.md).
/// From Settings, Account, while "I'm a coach" is on.
const coachClientsRoute = '/coach-clients';

/// One client of the coach: the week, notes, recent workouts.
String coachClientRoute(String clientId) => '$coachClientsRoute/$clientId';

/// One workout of a client, read only.
String coachClientWorkoutRoute(String clientId, String workoutId) =>
    '${coachClientRoute(clientId)}/workouts/${Uri.encodeComponent(workoutId)}';

/// A client's programs, routines and folders, and the program they follow.
String coachClientPlanRoute(String clientId) =>
    '${coachClientRoute(clientId)}/plan';

/// One program of a client, read only, with its days.
String coachClientProgramRoute(String clientId, String programId) =>
    '${coachClientPlanRoute(clientId)}/${Uri.encodeComponent(programId)}';

/// The coach's notifications and the requests waiting on either side.
const coachNotificationsRoute = '$coachClientsRoute/notifications';

/// Invite links and requests by member id.
const coachInvitesRoute = '$coachClientsRoute/invite';

/// Giving a program, routines or a folder of the coach's own to clients;
/// with [clientId] that client is chosen first.
String coachGiveRoute([String? clientId]) => clientId == null
    ? '$coachClientsRoute/give'
    : '$coachClientsRoute/give?client=$clientId';

/// A coach's invite, opened from `com.techcloud.soretoday://invite?token=…`.
String inviteRoute(String token) =>
    '/invite?token=${Uri.encodeQueryComponent(token)}';
