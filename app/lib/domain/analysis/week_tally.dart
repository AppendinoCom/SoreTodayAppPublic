import '../library/movement.dart';
import '../library/muscles.dart';
import '../model/exercise.dart';
import '../model/planned_set.dart';
import '../model/slot.dart';
import '../plan/day_estimate.dart';
import '../stats/muscle_volume.dart';
import 'finding.dart';
import 'plan_week.dart';

/// How much of a planned set is work: a working set whole, a set that
/// continues the one before it (a drop, partials, a hold, a myo-rep)
/// half, a warm-up nothing, and so is a set of cardio.
double plannedSetCredit(PlannedSet set) {
  if (set.cardio != null || set.meters != null) return 0;
  return switch (set.type) {
    SetType.warmup => 0,
    SetType.working => 1,
    SetType.drop ||
    SetType.partial ||
    SetType.hold ||
    SetType.myoRep ||
    SetType.extension => 0.5,
  };
}

/// The heaviness of a working set by its target reps; `null` when the
/// plan gives no count (`AMRAP`, a time).
RepBand? repBandOf(PlannedSet set) {
  final reps = set.reps;
  if (reps == null || !reps.isNumeric) return null;
  final middle = (reps.min! + reps.max!) / 2;
  if (middle <= 5.5) return RepBand.heavy;
  if (middle <= 12.5) return RepBand.moderate;
  return RepBand.light;
}

/// Whether [exercise] in [slot] is muscle work: not cardio, not a stretch.
/// A plank held for time is.
bool countsAsMuscleWork(Exercise exercise, Slot slot) {
  if (slot.inputMode == SetInputMode.distance) return false;
  if (isStrengthExercise(exercise)) return true;
  return exercise.inputMode == SetInputMode.time &&
      movementOf(exercise) == MovementFamily.core;
}

/// One exercise of one day, boiled down.
class SlotTally {
  const SlotTally({
    required this.dayId,
    required this.slot,
    required this.exercise,
    required this.workSets,
    required this.family,
    required this.shares,
    required this.repBands,
  });

  final String dayId;
  final Slot slot;

  /// `null` when the catalogue does not know the exercise.
  final Exercise? exercise;

  /// Credited work sets in the session; warm-ups count nothing.
  final double workSets;

  /// Its movement family; `null` when it is not classified.
  final MovementFamily? family;

  /// Share of a set each muscle takes; empty for anything that is not
  /// muscle work.
  final Map<String, double> shares;

  /// The heaviness of each working set with a rep count.
  final List<RepBand> repBands;

  String get slotId => slot.id;
  String get exerciseId => slot.exerciseId;

  bool get isMuscleWork => shares.isNotEmpty;

  /// Strength work the analysis cannot place in a movement pattern.
  bool get isUnclassified =>
      exercise == null || (isMuscleWork && family == null);
}

/// One day of the week, boiled down.
class DayTally {
  DayTally(this.day, this.slots)
    : workSets = slots.fold(0.0, (sum, s) => sum + s.workSets),
      minutes = estimateDayMinutes(day.routine),
      muscleSets = _muscleSets(slots);

  final PlanDay day;
  final List<SlotTally> slots;
  final double workSets;
  final int minutes;

  /// Sets for each muscle in this session.
  final Map<String, double> muscleSets;

  static Map<String, double> _muscleSets(List<SlotTally> slots) {
    final sets = <String, double>{};
    for (final slot in slots) {
      for (final MapEntry(key: muscle, value: share) in slot.shares.entries) {
        sets[muscle] = (sets[muscle] ?? 0) + slot.workSets * share;
      }
    }
    return sets;
  }
}

/// A week boiled down once for every check.
class WeekTally {
  WeekTally._(this.week, this.days);

  factory WeekTally.of(PlanWeek week, Map<String, Exercise> exercises) =>
      WeekTally._(week, [
        for (final day in week.days)
          DayTally(day, [
            for (final slot in day.routine.slots)
              _tallySlot(day.id, slot, exercises[slot.exerciseId]),
          ]),
      ]);

  final PlanWeek week;
  final List<DayTally> days;

  /// Weekly sets of [muscle]: its sets over the days, per seven days.
  double weeklySets(String muscle) =>
      days.fold(0.0, (sum, d) => sum + (d.muscleSets[muscle] ?? 0)) *
      week.perWeek;

  /// Every muscle with sets, by its weekly sets.
  Map<String, double> get weeklyMuscleSets {
    final muscles = {for (final day in days) ...day.muscleSets.keys};
    return {for (final muscle in muscles) muscle: weeklySets(muscle)};
  }

  /// What feeds [muscle] in a week, per seven days, most first.
  List<Cause> causesOf(String muscle) {
    final causes = [
      for (final day in days)
        for (final slot in day.slots)
          if ((slot.shares[muscle] ?? 0) * slot.workSets case final sets
              when sets > 0)
            Cause(
              dayId: day.day.id,
              slotId: slot.slotId,
              exerciseId: slot.exerciseId,
              sets: sets * week.perWeek,
            ),
    ];
    return causes..sort((a, b) => b.sets.compareTo(a.sets));
  }

  /// The days [muscle] gets at least [atLeast] sets on.
  List<DayTally> daysTraining(String muscle, {double atLeast = 1}) => [
    for (final day in days)
      if ((day.muscleSets[muscle] ?? 0) >= atLeast) day,
  ];

  Iterable<SlotTally> get slots => days.expand((day) => day.slots);

  /// Strength work the analysis could not place, once per exercise.
  List<SlotTally> get unclassified {
    final seen = <String>{};
    return [
      for (final slot in slots)
        if (slot.isUnclassified && seen.add(slot.exerciseId)) slot,
    ];
  }
}

SlotTally _tallySlot(String dayId, Slot slot, Exercise? exercise) {
  final isWork = exercise != null && countsAsMuscleWork(exercise, slot);
  final family = exercise == null ? null : movementOf(exercise);
  final countsReps =
      slot.inputMode != SetInputMode.time &&
      slot.inputMode != SetInputMode.distance;
  return SlotTally(
    dayId: dayId,
    slot: slot,
    exercise: exercise,
    workSets: isWork
        ? slot.sets.fold(0.0, (sum, set) => sum + plannedSetCredit(set))
        : 0,
    family: family == MovementFamily.other ? null : family,
    shares: isWork ? _withBack(volumeShares(exercise)) : const {},
    repBands: [
      if (isWork && countsReps)
        for (final set in slot.sets)
          if (set.type == SetType.working) ?repBandOf(set),
    ],
  );
}

/// [shares] with the whole back: as much of a set as the lats or the mid
/// back take, whichever takes more.
Map<String, double> _withBack(Map<String, double> shares) {
  final back = [
    shares[Muscle.lats] ?? 0,
    shares[Muscle.midBack] ?? 0,
  ].reduce((a, b) => a > b ? a : b);
  return back > 0 ? {...shares, Muscle.back: back} : shares;
}
