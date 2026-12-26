import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/records.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

final shareAt = DateTime.utc(2026, 12, 8, 17);

LoggedSet _set({
  num? weight,
  int? reps,
  int? seconds,
  num? meters,
  String? text,
}) => LoggedSet(
  type: SetType.working,
  index: 0,
  loggedAt: shareAt.add(const Duration(minutes: 30)),
  weight: weight,
  reps: reps,
  seconds: seconds,
  meters: meters,
  weightText: text,
);

/// A workout with one exercise of every kind and more than a square card
/// has room for.
final shareWorkout = Workout(
  id: 'w1',
  startedAt: shareAt,
  completedAt: shareAt.add(const Duration(minutes: 64)),
  exercises: [
    WorkoutExercise(
      exerciseId: 'bench',
      sets: [_set(weight: 100, reps: 5), _set(weight: 92.5, reps: 8)],
    ),
    WorkoutExercise(exerciseId: 'pullup', sets: [_set(reps: 12)]),
    WorkoutExercise(exerciseId: 'plank', sets: [_set(seconds: 75)]),
    WorkoutExercise(
      exerciseId: 'band',
      sets: [_set(text: 'Red', reps: 15)],
    ),
    WorkoutExercise(exerciseId: 'row', sets: [_set(weight: 60, reps: 10)]),
    WorkoutExercise(
      exerciseId: 'run',
      sets: [_set(seconds: 1530, meters: 5000)],
    ),
    WorkoutExercise(exerciseId: 'curl', sets: [_set(weight: 14, reps: 12)]),
  ],
);

const shareNames = {
  'bench': 'Bench press',
  'pullup': 'Pull-up',
  'plank': 'Plank',
  'band': 'Band pull-apart',
  'row': 'Barbell row',
  'run': 'Treadmill run',
  'curl': 'Dumbbell curl',
};

const shareRecords = {
  'bench': {RecordKind.weight, RecordKind.oneRepMax},
  'run': {RecordKind.distance},
};

/// [child] with the app's localizations, as the card needs them.
Widget localized(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Align(alignment: Alignment.topLeft, child: child),
);

/// Loads the fonts the app ships, so goldens show real type.
Future<void> loadAppFonts() async {
  final geist = FontLoader('Geist');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    geist.addFont(rootBundle.load('assets/fonts/Geist-$weight.ttf'));
  }
  await geist.load();
}
