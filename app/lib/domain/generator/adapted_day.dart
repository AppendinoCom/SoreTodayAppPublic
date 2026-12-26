import '../gym/gym.dart';
import '../gym/gym_fit.dart';
import '../gym/kettlebell_pairs.dart';
import '../gym/substitutes.dart';
import '../model/exercise.dart';
import '../model/routine.dart';
import '../model/slot.dart';
import 'slot_edits.dart';

/// One exercise of a program day the gym cannot do, and what stands in.
class DaySwap {
  const DaySwap({
    required this.slotId,
    required this.original,
    required this.replacement,
  });

  final String slotId;
  final Exercise original;

  /// `null` when nothing the gym allows trains the same muscle: the slot
  /// stays as planned and the lifter decides on the spot.
  final Exercise? replacement;
}

/// A program day made fit for a gym: the same slots, sets and order, the
/// exercises the gym cannot do swapped for ones it can.
class AdaptedDay {
  const AdaptedDay({required this.routine, required this.swaps});

  /// The day with the swaps made.
  final Routine routine;
  final List<DaySwap> swaps;

  /// The swaps that found a stand-in.
  List<DaySwap> get made => [
    for (final swap in swaps)
      if (swap.replacement != null) swap,
  ];

  /// Whether the gym needed anything changed.
  bool get changesAnything => swaps.isNotEmpty;
}

/// [day] adapted to [gym].
///
/// For each exercise the gym cannot do, the first of its plan's (or the
/// exercise's own) alternatives the gym allows stands in; without one,
/// the best substitute for the same muscle ([rankSubstitutes]). An
/// exercise already in the day, or one in [excluded], is never chosen.
/// The slot keeps its id and its sets, so the volume is the plan's.
AdaptedDay adaptDayToGym(
  Routine day,
  Map<String, Exercise> exercises,
  Gym gym, {
  Set<String> trained = const {},
  Set<String> excluded = const {},
}) {
  final inDay = {for (final slot in day.slots) slot.exerciseId};
  final swaps = <DaySwap>[];
  final slots = <Slot>[];
  for (final slot in day.slots) {
    final original = exercises[slot.exerciseId];
    if (original == null || gymFitOf(original, gym) != GymFit.missing) {
      slots.add(slot);
      continue;
    }
    final taken = {...inDay, ...excluded};
    final replacement =
        _planned(slot, original, exercises, gym, taken) ??
        rankSubstitutes(
          original,
          exercises.values,
          gym: gym,
          trained: trained,
          except: taken,
          limit: 1,
        ).firstOrNull;
    swaps.add(
      DaySwap(slotId: slot.id, original: original, replacement: replacement),
    );
    if (replacement == null) {
      slots.add(slot);
    } else {
      inDay.add(replacement.id);
      slots.add(copySlot(slot, exerciseId: replacement.id));
    }
  }
  return AdaptedDay(
    routine: Routine(
      id: day.id,
      name: day.name,
      slots: slots,
      progression: day.progression,
    ),
    swaps: swaps,
  );
}

Exercise? _planned(
  Slot slot,
  Exercise original,
  Map<String, Exercise> exercises,
  Gym gym,
  Set<String> taken,
) {
  final ids = slot.substitutionIds ?? original.substitutionIds;
  for (final id in ids) {
    final candidate = exercises[id];
    if (candidate == null || candidate.isArchived || taken.contains(id)) {
      continue;
    }
    if (gymFitOf(candidate, gym) == GymFit.possible &&
        hasKettlebellsFor(candidate, gym)) {
      return candidate;
    }
  }
  return null;
}
