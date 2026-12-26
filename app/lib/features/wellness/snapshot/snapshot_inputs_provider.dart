import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/score_snapshot.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/heart_zones_provider.dart';
// The names of what is planned are Today's; it does not import this
// feature.
import '../../today/today_text.dart' show upcomingName;
import '../age/age_providers.dart';
import '../readiness/plan_today.dart';
import '../readiness/readiness_providers.dart';
import '../wellness_providers.dart';

/// Everything the score snapshots are worked out from: the providers the
/// Wellness screens read, so the web shows the numbers the app does.
final snapshotInputsProvider = Provider<SnapshotInputs>(
  (ref) => SnapshotInputs(
    history: ref.watch(readinessHistoryProvider),
    sessions: ref.watch(daySessionsProvider),
    trainingMinutes: ref.watch(trainingMinutesProvider),
    logStart: ref.watch(logStartProvider),
    today: _planned(
      ref.watch(planTodayProvider),
      ref.watch(wellnessTodayProvider),
    ),
    zones: ref.watch(automaticHeartZonesProvider),
  ),
);

TodayPlanned _planned(PlanToday plan, CalendarDay today) {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final cardio = plan.cardio;
  final name =
      plan.liftingName ?? (cardio == null ? null : upcomingName(l10n, cardio));
  return TodayPlanned(
    day: today,
    expectedStrain: plan.expectedStrain,
    lifting: plan.lifting,
    cardio: plan.hasCardio,
    name: name == null || name.isEmpty ? null : name,
  );
}
