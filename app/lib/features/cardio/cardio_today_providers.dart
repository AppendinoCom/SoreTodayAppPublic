import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_suggestion.dart';
import '../../domain/cardio/planned_suggestion.dart';
import '../../domain/week_planner/cardio_distribution.dart';
import '../../domain/week_planner/planned_session.dart';
import '../today/day_advice_providers.dart';
import '../today/today_outlook_provider.dart';
import '../week_planner/week_planner.dart';

export '../today/day_advice_providers.dart' show cardioTodayProvider;

/// Today's suggestion while cardio is still needed today: easy only after
/// a hard or long session earlier today.
final todayCardioSuggestionProvider = Provider<CardioSuggestion?>((ref) {
  final entry = ref.watch(cardioTodayProvider);
  if (entry is CardioForToday && _blockToday(ref, entry.advice)) {
    final block = _afterLifting(ref);
    if (block != null) return block;
  }
  if (entry is CardioForToday && entry.advice.why == AdviceWhy.plannedToday) {
    if (_plannedToday(ref) case final planned?) {
      return _fromPlan(ref, planned, entry.advice);
    }
  }
  if (entry is CardioForToday && entry.advice.easyOnly) {
    return _suggest(
      ref,
      ref.watch(clockProvider)(),
      easyOnly: true,
      forReadiness: entry.advice.forReadiness,
    );
  }
  return ref.watch(cardioSuggestionProvider);
});

/// Once today is covered, the session for the next cardio day, as it will
/// look on that morning (today counts as yesterday then); `null`
/// otherwise or while the settings load.
final nextCardioSuggestionProvider = Provider<CardioSuggestion?>((ref) {
  final entry = ref.watch(cardioTodayProvider);
  if (entry is! CardioForLater) return null;
  return _suggest(ref, entry.day.momentFor(ref.watch(clockProvider)()));
});

/// Once today is covered, what more today would be: easy only after a
/// hard or long session; `null` otherwise or while the settings load.
final moreCardioTodayProvider = Provider<CardioSuggestion?>((ref) {
  final entry = ref.watch(cardioTodayProvider);
  if (entry is! CardioForLater) return null;
  return _suggest(
    ref,
    ref.watch(clockProvider)(),
    easyOnly: entry.easyOnly,
    forReadiness: entry.forReadiness,
  );
});

/// Whether today's cardio is the block after lifting: the advice says
/// so, or the only cardio today's plan has is one.
bool _blockToday(Ref ref, DayAdvice advice) {
  if (advice.why == AdviceWhy.afterLifting) return true;
  if (advice.why != AdviceWhy.plannedToday) return false;
  final cardio = [
    for (final s
        in ref.watch(plannedWeekProvider)?.todayItems ??
            const <PlannedSession>[])
      if (s.kind == PlannedKind.cardio) s,
  ];
  return cardio.isNotEmpty && cardio.every((s) => s.isAfterLifting);
}

/// Today's first cardio of the plan still to do, not a block after
/// lifting; `null` when there is none.
PlannedSession? _plannedToday(Ref ref) {
  final remaining = ref.watch(todayOutlookProvider)?.remaining ?? const [];
  for (final u in remaining) {
    final planned = u.planned;
    if (u.kind != PlannedKind.cardio || planned == null) continue;
    if (planned.cardio != null && !planned.isAfterLifting) return planned;
  }
  return null;
}

/// [planned] as today's suggestion, on its activity and for its time.
CardioSuggestion? _fromPlan(Ref ref, PlannedSession planned, DayAdvice advice) {
  final prefs = ref.watch(cardioPrefsProvider).value;
  final cardio = planned.cardio;
  if (prefs == null || cardio == null) return null;
  return suggestPlannedCardio(
    CardioContext(
      now: ref.watch(clockProvider)(),
      available: ref.watch(availableCardioProvider),
      prefs: prefs,
      history: ref.watch(cardioActivitiesProvider),
    ),
    type: cardio.type,
    modality: cardio.modality,
    built: cardio.built,
    minutes: switch (plannedMinutesOf(planned)) {
      0 => prefs.standalone.minutes,
      final minutes => minutes,
    },
    easyOnly: advice.easyOnly,
  );
}

/// The block after today's lifting the settings ask for.
CardioSuggestion? _afterLifting(Ref ref) {
  final prefs = ref.watch(cardioPrefsProvider).value;
  if (prefs == null) return null;
  return suggestAfterLifting(
    CardioContext(
      now: ref.watch(clockProvider)(),
      available: ref.watch(availableCardioProvider),
      prefs: prefs,
      history: ref.watch(cardioActivitiesProvider),
    ),
  );
}

CardioSuggestion? _suggest(
  Ref ref,
  DateTime now, {
  bool easyOnly = false,
  bool forReadiness = false,
}) {
  final prefs = ref.watch(cardioPrefsProvider).value;
  if (prefs == null) return null;
  final available = ref.watch(availableCardioProvider);
  final pick = ref.watch(cardioPickProvider);
  return suggestCardio(
    CardioContext(
      now: now,
      available: available,
      prefs: prefs,
      history: ref.watch(cardioActivitiesProvider),
      legFreshness: ref.watch(legFreshnessProvider),
    ),
    // Picked by hand, even what the lifter does not usually do.
    on: pick != null && ref.watch(gymCardioProvider).contains(pick)
        ? pick
        : null,
    easyOnly: easyOnly,
    forReadiness: forReadiness,
  );
}
