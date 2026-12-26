// What the Smart workout feature offers to the rest of the app: the card
// that leads to it and the settings tile of the training profile. Other
// features import this file and nothing else from here.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/training_profile_providers.dart';
import '../../domain/model/routine.dart';
import '../../domain/today/smart_entry.dart' show SmartContinue;
import '../../l10n/generated/app_localizations.dart';
import 'generate_controller.dart';
import 'smart_labels.dart';

export 'smart_today_offer.dart';

/// What the settings tile of the training profile says: the goal and
/// the days per week.
String trainingProfileSubtitle(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final profile = ref.watch(trainingSetupProvider).value?.profile;
  if (profile == null) return '';
  return l10n.profileSettingsSubtitle(
    goalLabel(l10n, profile.goal),
    profile.daysPerWeek,
  );
}

/// The Smart workout proposed for today as it would start, with what the
/// day's Readiness answer made of it (READINESS_PLAN.md §11.6): what the
/// plan's expected Strain counts for a week-plan day made by the Smart
/// workout. `null` while it loads, when it is for a later day, or while a
/// workout is in progress.
final smartPlanTodayProvider = Provider<Routine?>((ref) {
  final state = ref.watch(generateProvider);
  if (state == null || !state.day.isToday) return null;
  if (state.smartDay.entry is SmartContinue) return null;
  if (state.workout.picks.isEmpty) return null;
  return state.workout.planToStart('');
});
