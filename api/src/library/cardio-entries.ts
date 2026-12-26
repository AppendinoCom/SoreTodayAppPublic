const MACHINE = 'cardio-machine';
const NO_EQUIPMENT = 'bodyweight';

/**
 * The cardio exercises the app adds to the bundled library (`cardioLibraryEntries` in the app):
 * the library has no rower or air bike. All are logged by distance and train Cardio.
 */
export const CARDIO_ENTRIES: readonly (readonly [
  libraryId: string,
  name: string,
  equipment: string,
])[] = [
  ['cardio-treadmill', 'Treadmill Run', MACHINE],
  ['cardio-rowing', 'Rowing Machine', MACHINE],
  ['cardio-bike', 'Stationary Bike', MACHINE],
  ['cardio-air-bike', 'Air Bike', MACHINE],
  ['cardio-elliptical', 'Elliptical', MACHINE],
  ['cardio-stairs', 'Stair Climber', MACHINE],
  ['cardio-ski-erg', 'Ski Erg', MACHINE],
  ['cardio-walk', 'Walk', NO_EQUIPMENT],
  ['cardio-swim', 'Swimming', NO_EQUIPMENT],
  ['cardio-cycle', 'Cycling', NO_EQUIPMENT],
  ['cardio-hike', 'Hiking', NO_EQUIPMENT],
  ['cardio-other', 'Other Activity', NO_EQUIPMENT],
];
