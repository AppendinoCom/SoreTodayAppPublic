import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/language_providers.dart';
import '../../data/reminder_providers.dart';
import '../../data/workout_reminders.dart';

/// Keeps the system's workout reminders in step with the plan, the
/// setting and what was trained: set again whenever one of them changes,
/// so starting today's workout takes today's reminder back. Called once,
/// at the start of the app.
void keepWorkoutReminderCurrent(ProviderContainer container) {
  void apply(
    AsyncValue<List<DateTime>?>? previous,
    AsyncValue<List<DateTime>?> next,
  ) {
    if (!next.hasValue) return;
    final reminders = container.read(workoutRemindersProvider);
    final times = next.value;
    if (times == null) {
      // Only take back what this run of the app may have set.
      if (previous?.value != null) reminders.cancelAll();
      return;
    }
    final l10n = container.read(appTextsProvider);
    reminders.schedule(times, title: l10n.remindTitle, body: l10n.remindBody);
  }

  container
    ..listen(reminderTimesProvider, apply, fireImmediately: true)
    // Those already set are written again in the new language.
    ..listen(appLanguageProvider, (_, _) {
      final times = container.read(reminderTimesProvider);
      apply(times, times);
    });
}
