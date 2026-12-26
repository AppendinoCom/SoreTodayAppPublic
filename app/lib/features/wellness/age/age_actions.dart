import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/focus_routes.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/profile_sections.dart';
import '../../../l10n/generated/app_localizations.dart';

/// *Add birth year*: where the app keeps it in the current focus.
void openBirthYear(BuildContext context) {
  final prefs = ProviderScope.containerOf(context).read(prefsProvider).value;
  context.go(birthYearRoute(prefs?.focus ?? AppFocus.workouts));
}

/// Where the card says the birth year goes: with the heart rate zones
/// while Profile has them, else Profile's Body section (Wellness focus,
/// docs/APP_FOCUS.md 5.2).
String needsBirthYearText(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final prefs = ProviderScope.containerOf(context).read(prefsProvider).value;
  final sections = profileSections(prefs?.focus ?? AppFocus.workouts);
  return sections.contains(ProfileSection.heartRate)
      ? l10n.baNeedsBirthYear
      : l10n.baNeedsBirthYearBody;
}
