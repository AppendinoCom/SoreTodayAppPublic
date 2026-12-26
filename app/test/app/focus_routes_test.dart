import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/focus_routes.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/domain/settings/app_focus.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

/// The route guard of Wellness focus (docs/APP_FOCUS.md part 6): links into
/// hidden surfaces open Today; everything else opens as usual.
void main() {
  final hidden = [
    workoutsRoute,
    programRoute,
    routinesRoute,
    programLibraryRoute,
    progressRoute,
    recordsRoute,
    activityRoute,
    '/history',
    '/workouts',
    workoutRoute('w1'),
    programDayRoute(1, 'd1'),
    programEditorRoute('p1'),
    dayEditorRoute('p1', 1, 'd1'),
    routineEditorRoute(),
    routineEditorRoute('r1'),
    exercisePickerRoute,
    exerciseRoute('bench'),
    exercisesRoute,
    gymsRoute,
    gymEditorRoute(),
    gymEditorRoute('g1'),
    generateRoute,
    plannedWeekRoute,
    trainingProfileRoute,
    platesSettingsRoute,
    planAnalysisRoute,
    weekPlanRoute,
    cardioRoute,
    cardioChooseRoute,
    cardioProgressRoute,
    importSourcesRoute,
    foreignImportRoute,
    heartZonesRoute,
  ];
  final shown = [
    todayRoute,
    wellnessRoute,
    sleepRoute,
    readinessRoute,
    strainLoadRoute,
    biologicalAgeRoute,
    profileRoute,
    wellnessSettingsRoute,
    wellnessGuideRoute,
    bodyWeightRoute,
    recoveryRoute,
    historyWorkoutRoute('w1'),
    onboardingRoute,
  ];

  test('Wellness focus sends every hidden surface to Today', () {
    for (final path in hidden) {
      expect(focusRedirect(AppFocus.wellness, path), todayRoute, reason: path);
    }
  });

  test('Wellness focus opens the surfaces it keeps', () {
    for (final path in shown) {
      expect(focusRedirect(AppFocus.wellness, path), isNull, reason: path);
    }
  });

  test('Workouts focus opens everything', () {
    for (final path in [...hidden, ...shown]) {
      expect(focusRedirect(AppFocus.workouts, path), isNull, reason: path);
    }
  });

  test('a path only starting like a hidden one is not hidden', () {
    expect(hiddenInFocus(AppFocus.wellness, '/programs-old'), isFalse);
    expect(hiddenInFocus(AppFocus.wellness, '/days'), isFalse);
  });

  test('the Day page of the Wellness trends opens in Wellness focus', () {
    final day = wellnessDayRoute(CalendarDay(2026, 12, 13));
    expect(day, '/wellness/day/2026-12-13');
    expect(focusRedirect(AppFocus.wellness, day), isNull);
  });

  test('Add birth year opens a page the focus keeps', () {
    expect(birthYearRoute(AppFocus.workouts), heartZonesRoute);
    final wellness = birthYearRoute(AppFocus.wellness);
    expect(wellness, profileRoute);
    expect(focusRedirect(AppFocus.wellness, wellness), isNull);
  });
}
