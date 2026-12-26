/// The weights and thresholds of Strain and training load (docs/WELLNESS.md
/// part 4). Starting values to tune on real data ("Decisions the owner can
/// change", 4); every rule of part 4 reads them from here.
library;

// Load points (§4.1). One point is one minute of cardio at zone 3.

/// Points of a working set of lifting.
const hardSetPoints = 3.0;

/// Points of an easy working set: one left this far from failure or more
/// (`easySetRir`, the same rule as the muscle recovery model).
const easySetPoints = 1.5;

// Strain (§4.2).

/// The Strain a lifter's usual training day reads as is
/// `100 × (1 − e^(−usualDayShare))`: 0.916 makes it 60.
const usualDayShare = 0.916;

/// The personal scale is held within these.
const minStrainScale = 40.0;
const maxStrainScale = 150.0;

/// The scale while there are too few training days to know the usual one.
const defaultStrainScale = 75.0;

/// Days the usual training day is taken from, the day itself included.
const strainScaleDays = 42;

/// Training days needed in [strainScaleDays] for a personal scale.
const minTrainingDaysForScale = 6;

// Training load (§4.3).

/// The days of "this week", today included.
const loadWeekDays = 7;

/// The days the usual week is taken from, today included: six weeks.
const usualLoadDays = 42;

/// Training days needed in [usualLoadDays] before the status means
/// anything; with fewer it is Calibrating.
const minTrainingDaysForLoad = 8;

/// A log younger than this many days is Calibrating.
const minLogDaysForLoad = 28;

/// The lower ends of the statuses Steady, Building, Pushing and
/// Overreaching; each band includes its lower end.
const steadyFrom = 0.8;
const buildingFrom = 1.1;
const pushingFrom = 1.3;
const overreachingFrom = 1.5;

/// Weeks the Strain and load page charts.
const loadChartWeeks = 6;
