import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'training_app.dart';
import 'first_start.dart';

Map<String, Object?> _entry(
  String id,
  String name,
  String muscle,
  List<String> equipment, {
  List<String> secondary = const [],
}) => {
  'id': id,
  'name': name,
  'muscles': [muscle],
  'secondary': secondary,
  'equipment': equipment,
  'steps': ['Do it.'],
};

/// A small library with something for every part of the body and for a
/// gym with dumbbells, a big gym and no gym at all. Its bench press is
/// the one the training history calls "Bench Press".
final gymLibrary = jsonEncode({
  'version': 'gyms',
  'exercises': [
    _entry(
      '0025',
      'Barbell Bench Press',
      'Chest',
      ['barbell'],
      secondary: ['Triceps'],
    ),
    _entry('0289', 'Dumbbell Bench Press', 'Chest', ['dumbbell']),
    _entry('0662', 'Push-Up', 'Chest', ['bodyweight']),
    _entry('0308', 'Dumbbell Fly', 'Chest', ['dumbbell']),
    _entry('0405', 'Dumbbell Seated Shoulder Press', 'Front Delts', [
      'dumbbell',
    ]),
    _entry('0334', 'Dumbbell Lateral Raise', 'Side Delts', ['dumbbell']),
    _entry('0241', 'Cable Pushdown', 'Triceps', ['cable']),
    _entry('0283', 'Diamond Push-Up', 'Triceps', ['bodyweight']),
    _entry('0652', 'Pull-Up', 'Lats', ['bodyweight', 'pull-up-bar']),
    _entry('0293', 'Dumbbell Bent Over Row', 'Mid Back', ['dumbbell']),
    _entry('0294', 'Dumbbell Biceps Curl', 'Biceps', ['dumbbell']),
    _entry('0043', 'Barbell Full Squat', 'Quads', ['barbell']),
    _entry('1760', 'Dumbbell Goblet Squat', 'Quads', ['dumbbell']),
    _entry('0085', 'Barbell Romanian Deadlift', 'Hamstrings', ['barbell']),
    _entry('1459', 'Dumbbell Romanian Deadlift', 'Hamstrings', ['dumbbell']),
    _entry('0274', 'Crunch Floor', 'Abs', ['bodyweight']),
  ],
});

const homeGym = Gym(id: 'home', name: 'Home', equipment: {'dumbbell', 'bench'});
const bigGym = Gym(
  id: 'big',
  name: 'Iron Works',
  // A big gym has plates and a rack for its barbell; with the detailed
  // catalogue a coarse "barbell" alone is only the bar.
  equipment: {
    'barbell',
    'weight-plates',
    'squat-rack',
    'dumbbell',
    'bench',
    'cable',
    'pull-up-bar',
  },
);

/// Brings [gymLibrary] into [db].
Future<void> seedGymLibrary(AppDatabase db) => ExerciseLibraryService(
  db,
  ExerciseRepository(db),
  SettingsRepository(db),
  () async => LibraryMatcher(decodeExerciseLibrary(gymLibrary)),
).sync();

/// Saves [gyms]; the lifter trains at [active].
Future<void> seedGyms(
  AppDatabase db,
  List<Gym> gyms, {
  required Gym? active,
}) async {
  await GymRepository(db).restoreAll(gyms);
  await SettingsRepository(db).put(AppPrefs.keyActiveGym, active?.id);
}

/// Starts the app on [db] with the clock at [trainingNow] and further
/// [overrides].
Future<void> pumpFitbodApp(
  WidgetTester tester,
  AppDatabase db, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => trainingNow),
        ...overrides,
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens a full-screen route over the app.
Future<void> pushRoute(WidgetTester tester, String route) async {
  final router = GoRouter.of(tester.element(find.byType(FloatingTabBar)));
  router.push<Object?>(route).ignore();
  await tester.pumpAndSettle();
}
