import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/catalogue/owned_offers.dart';
import '../domain/catalogue/plan_offer.dart';
import '../domain/catalogue/shown_offers.dart';
import 'built_in_programs.dart';
import 'providers.dart';
import 'routine_providers.dart';
import 'template_providers.dart';

/// The ready-made plans the lifter can pick, each once, named in the given
/// language. Keeps what it has while the lifter's own plans are read again.
final planOffersProvider = Provider.family<AsyncValue<List<PlanOffer>>, String>(
  (ref, languageCode) {
    final offers = ref.watch(_allOffersProvider(languageCode));
    final owned = ref.watch(ownedOffersProvider);
    if (owned.value == null && owned.isLoading) return const AsyncLoading();
    return offers.whenData(
      (offers) => offersToShow(offers, owned: owned.value ?? const {}),
    );
  },
);

/// Every plan that comes with the app, the public copies next to their
/// originals.
final _allOffersProvider = FutureProvider.family<List<PlanOffer>, String>(
  (ref, languageCode) async => planOffers(
    await ref.watch(builtInIndexProvider.future),
    await ref.watch(planTemplatesProvider.future),
    languageCode: languageCode,
  ),
);

/// The ids of the ready-made plans the lifter has already.
final ownedOffersProvider = FutureProvider<Set<String>>((ref) async {
  ref.watch(dataEpochProvider);
  final stored = await ref.watch(programRepositoryProvider).library();
  return ownedOffers(
    // What is owned does not depend on the language of the names.
    await ref.watch(_allOffersProvider('en').future),
    programs: [for (final entry in stored) entry.program],
    routines: [
      for (final entry in await ref.watch(routinesProvider.future))
        entry.routine,
    ],
  );
});
