import '../builtin/built_in_program.dart';
import '../model/program.dart';
import '../model/routine.dart';
import 'plan_offer.dart';

/// The ids of those [offers] the lifter has already.
///
/// A program of the catalogue is known by its id. Everything else is added
/// as a copy with ids of its own, so there the routines say where they come
/// from: a folder counts as long as one of its routines is left, a starter
/// program as long as one of its days is.
Set<String> ownedOffers(
  Iterable<PlanOffer> offers, {
  required Iterable<Program> programs,
  required Iterable<Routine> routines,
}) {
  final programIds = {for (final program in programs) program.id};
  final fromDays = {
    for (final program in programs)
      for (final day in program.days) ?day.origin,
  };
  final fromRoutines = {for (final routine in routines) ?routine.origin};
  return {
    for (final offer in offers)
      if (switch (offer) {
        BuiltInOffer(:final entry) when !entry.isRoutineFolder =>
          ownedCopyOf(entry, programIds) != null,
        ProgramTemplateOffer() => fromDays.contains(offer.id),
        BuiltInOffer() ||
        RoutineTemplateOffer() => fromRoutines.contains(offer.id),
      })
        offer.id,
  };
}
