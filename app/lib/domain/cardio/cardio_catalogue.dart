import '../library/equipment.dart';
import '../library/exercise_library.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/slot.dart';
import 'cardio_modality.dart';

/// The library entry each modality is trained with: one of the library's
/// where it has a clean one, otherwise one of the app's own below.
const _primaryLibraryIds = <CardioModality, String>{
  CardioModality.outdoorRun: '0685',
  CardioModality.treadmill: 'cardio-treadmill',
  CardioModality.rowing: 'cardio-rowing',
  CardioModality.bike: 'cardio-bike',
  CardioModality.airBike: 'cardio-air-bike',
  CardioModality.elliptical: 'cardio-elliptical',
  CardioModality.stairClimber: 'cardio-stairs',
  CardioModality.skiErg: 'cardio-ski-erg',
  CardioModality.jumpRope: '2612',
  CardioModality.walk: 'cardio-walk',
  CardioModality.swim: 'cardio-swim',
  CardioModality.outdoorCycle: 'cardio-cycle',
  CardioModality.hike: 'cardio-hike',
  CardioModality.other: 'cardio-other',
};

/// Library entries that are a modality too, for the stats.
const _libraryModalities = <String, CardioModality>{
  '0684': CardioModality.treadmill,
  '0798': CardioModality.bike,
  '2138': CardioModality.bike,
  '2141': CardioModality.elliptical,
  '2331': CardioModality.elliptical,
  '2142': CardioModality.skiErg,
  '2311': CardioModality.stairClimber,
  '3666': CardioModality.walk,
};

/// The id among the app's exercises of the exercise [modality] is
/// trained with.
String cardioExerciseId(CardioModality modality) =>
    '$libraryIdPrefix${_primaryLibraryIds[modality]}';

/// The cardio entries the app adds to the bundled library, written here
/// because the library has no rower or air bike of its own.
const cardioLibraryEntries = [
  LibraryEntry(
    id: 'cardio-treadmill',
    name: 'Treadmill Run',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Start walking at an easy speed and raise it to your target.',
      'Run tall with relaxed shoulders, landing under your hips.',
      'Use a 1 % incline to match running outside.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-rowing',
    name: 'Rowing Machine',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Push with the legs first, then swing the back, then pull the arms.',
      'Return in reverse order: arms, back, then bend the knees.',
      'Keep the damper at a middle setting; drive harder to go faster.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-bike',
    name: 'Stationary Bike',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Set the saddle so the knee stays slightly bent at the bottom.',
      'Pedal smoothly at 80 to 100 revolutions per minute.',
      'Raise the resistance rather than the cadence for hard parts.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-air-bike',
    name: 'Air Bike',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Push and pull the handles while you pedal.',
      'The harder you work, the more the fan resists.',
      'Ease off fully in the rest parts of intervals.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-elliptical',
    name: 'Elliptical',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Stand tall and keep your heels down through the stride.',
      'Push and pull the handles to share the work with the arms.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-stairs',
    name: 'Stair Climber',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Step with the whole foot and stand upright.',
      'Rest your hands lightly on the rails; do not lean on them.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-ski-erg',
    name: 'Ski Erg',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.cardioMachine],
    inputMode: SetInputMode.distance,
    steps: [
      'Reach high, then pull down by hinging at the hips.',
      'Finish with the hands past the hips and stand back up.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-walk',
    name: 'Walk',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.bodyweight],
    inputMode: SetInputMode.distance,
    steps: [
      'Walk briskly with an upright posture and a natural arm swing.',
      'On a treadmill, raise the incline to make it harder.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-swim',
    name: 'Swimming',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.bodyweight],
    inputMode: SetInputMode.distance,
    steps: [
      'Keep the body long and level, the head in line with the spine.',
      'Breathe out under water so the breath in is quick.',
      'Swim easy lengths first; rest at the wall between repeats.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-cycle',
    name: 'Cycling',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.bodyweight],
    inputMode: SetInputMode.distance,
    steps: [
      'Set the saddle so the knee stays slightly bent at the bottom.',
      'Shift to an easier gear before a climb, not on it.',
      'Keep a cadence you could hold for an hour on easy rides.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-hike',
    name: 'Hiking',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.bodyweight],
    inputMode: SetInputMode.distance,
    steps: [
      'Take short steps uphill and keep a pace you can talk at.',
      'Go down with soft knees; poles spare the legs on descents.',
    ],
  ),
  LibraryEntry(
    id: 'cardio-other',
    name: 'Other Activity',
    primaryMuscles: [Muscle.cardio],
    equipment: [Equipment.bodyweight],
    inputMode: SetInputMode.distance,
    steps: ['Log the time and how hard it felt.'],
  ),
];

/// [library] with the app's own cardio entries it does not have yet. The
/// version changes with them, so the app brings them in once.
ExerciseLibrary withCardioEntries(ExerciseLibrary library) {
  final missing = [
    for (final entry in cardioLibraryEntries)
      if (!library.byId.containsKey(entry.id)) entry,
  ];
  if (missing.isEmpty) return library;
  return ExerciseLibrary(
    version: '${library.version}+cardio${cardioLibraryEntries.length}',
    entries: [...library.entries, ...missing],
  );
}

final _byLibraryId = <String, CardioModality>{
  for (final MapEntry(:key, :value) in _primaryLibraryIds.entries) value: key,
  ..._libraryModalities,
};

final _byName = <RegExp, CardioModality>{
  RegExp('row', caseSensitive: false): CardioModality.rowing,
  RegExp('treadmill', caseSensitive: false): CardioModality.treadmill,
  RegExp('air ?bike|assault', caseSensitive: false): CardioModality.airBike,
  RegExp('bike|cycl|spin', caseSensitive: false): CardioModality.bike,
  RegExp('ellipt|cross trainer', caseSensitive: false):
      CardioModality.elliptical,
  RegExp('stair|stepmill', caseSensitive: false): CardioModality.stairClimber,
  RegExp('ski', caseSensitive: false): CardioModality.skiErg,
  RegExp('rope', caseSensitive: false): CardioModality.jumpRope,
  RegExp('swim', caseSensitive: false): CardioModality.swim,
  RegExp('hike|hiking', caseSensitive: false): CardioModality.hike,
  RegExp('walk', caseSensitive: false): CardioModality.walk,
  RegExp('run|jog', caseSensitive: false): CardioModality.outdoorRun,
};

/// The modality [exercise] is: by its library entry, else by its name
/// when it is logged by distance. `null` for anything else.
CardioModality? modalityOfExercise(Exercise exercise) {
  final known = _byLibraryId[exercise.libraryId];
  if (known != null) return known;
  if (exercise.inputMode != SetInputMode.distance) return null;
  for (final MapEntry(:key, :value) in _byName.entries) {
    if (key.hasMatch(exercise.storedName)) return value;
  }
  return null;
}
