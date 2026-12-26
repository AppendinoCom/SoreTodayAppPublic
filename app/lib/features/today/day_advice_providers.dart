import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/today_training_providers.dart';
import '../../domain/today/cardio_today.dart';
import '../../domain/today/smart_entry.dart';
import '../../domain/week_planner/planned_session.dart';
import '../week_planner/week_planner.dart';
import '../wellness/wellness.dart';
import 'today_outlook_provider.dart';

export '../../domain/today/cardio_today.dart';
export '../../domain/today/smart_entry.dart';

/// Today's planned sessions of [kind] that no workout of today matched
/// yet, from the planned week, the program or the routine week.
int _plannedTodayLeft(Ref ref, PlannedKind kind) =>
    ref
        .watch(todayOutlookProvider)
        ?.remaining
        .where((u) => u.kind == kind)
        .length ??
    0;

List<PlannedSession> _upcoming(Ref ref) =>
    ref.watch(upcomingPlansProvider).value ?? const <PlannedSession>[];

bool _weekPlanned(Ref ref) =>
    ref.watch(plannedWeekProvider)?.isAccepted ?? false;

/// Whether lifting is still needed today: what Today, Workouts and the
/// Smart workout all show.
final smartEntryProvider = Provider<SmartEntry>(
  (ref) => smartEntry(
    ref.watch(todayTrainingProvider),
    plannedToday: _plannedTodayLeft(ref, PlannedKind.strength),
    upcoming: _upcoming(ref),
  ),
);

/// Whether cardio is still needed today: what Workouts and the Cardio
/// screen show. Without a planned week, the weekly cardio goal can ask
/// for cardio today when the days left would not hold it. A day answered
/// *Go lighter* for Readiness is easy only (READINESS_PLAN.md §11.5).
final cardioTodayProvider = Provider<CardioTodayEntry>((ref) {
  final progress = ref.watch(cardioSuggestionProvider)?.progress;
  final left = progress == null || _weekPlanned(ref)
      ? 0
      : progress.easyLeft + progress.hardLeft;
  final prefs = ref.watch(cardioPrefsProvider).value;
  return cardioTodayEntry(
    ref.watch(todayTrainingProvider),
    plannedToday: _plannedTodayLeft(ref, PlannedKind.cardio),
    upcoming: _upcoming(ref),
    cardioLeft: left,
    afterLiftingDue:
        prefs != null &&
        prefs.plansCardio &&
        prefs.afterLifting.on &&
        !(progress?.isDone ?? false),
    readiness: ref.watch(todayReadinessEaseProvider),
  );
});

/// What [kind]'s advice was decided from, for the line under it.
final adviceBasisProvider = Provider.family<AdviceBasis, PlannedKind>((
  ref,
  kind,
) {
  final training = ref.watch(todayTrainingProvider);
  final weekPlan = _weekPlanned(ref);
  return AdviceBasis(
    trainedToday: training.lifted || training.cardio.isNotEmpty,
    fromHealth: training.cardio.any((c) => c.imported),
    healthOrigin: training.cardio
        .map((c) => c.importedFrom)
        .nonNulls
        .firstOrNull,
    weekPlan: weekPlan,
    cardioGoal: kind == PlannedKind.cardio && !weekPlan,
  );
});
