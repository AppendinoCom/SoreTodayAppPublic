import 'plan_offer.dart';

/// These [offers] with each plan once. Where a plan is among them next to
/// its public copy (see `BuiltInProgram.publicCopy`), the lifter is offered
/// the copy. One they have already, by the ids in [owned], stands in the
/// place of its copy: what they follow is what they find.
List<PlanOffer> offersToShow(
  List<PlanOffer> offers, {
  required Set<String> owned,
}) {
  final ids = {for (final offer in offers) offer.id};
  final originals = {
    for (final offer in offers)
      if (_copyOf(offer) case final copy? when ids.contains(copy)) copy: offer,
  };
  return [
    for (final offer in offers)
      if (originals[offer.id] case final original?
          when owned.contains(original.id)) ...[
        original,
        if (owned.contains(offer.id)) offer,
      ] else if (!ids.contains(_copyOf(offer)))
        offer,
  ];
}

String? _copyOf(PlanOffer offer) => switch (offer) {
  BuiltInOffer(:final entry) => entry.publicCopy,
  ProgramTemplateOffer() || RoutineTemplateOffer() => null,
};
