import '../../domain/settings/wellness_prefs.dart';
import '../../domain/wellness/readiness_answer.dart';
import '../settings_repository.dart';

/// The one-time move of the old `readinessChoices` list into one settings
/// row a day (READINESS_PLAN.md §11.8). Days that already have a row keep
/// it; the list is deleted once its days are written. Runs again if a
/// device on an older version syncs the list back. Returns whether
/// anything was written.
Future<bool> moveReadinessChoices(
  SettingsRepository settings,
  Map<String, Object?> stored,
) async {
  final legacy = stored[WellnessPrefs.legacyKeyLowDayChoices];
  if (!stored.containsKey(WellnessPrefs.legacyKeyLowDayChoices)) return false;
  final entries = [
    if (legacy is List)
      for (final entry in legacy)
        if (entry is String) entry,
  ];
  for (final MapEntry(key: day, value: answer) in answersFromLowDayChoices(
    entries,
  ).entries) {
    final key = ReadinessAnswers.settingsKeyOf(day);
    if (stored.containsKey(key)) continue;
    await settings.put(key, answer.toJson());
  }
  await settings.put(WellnessPrefs.legacyKeyLowDayChoices, null);
  return true;
}
