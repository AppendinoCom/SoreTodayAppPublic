import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/language_providers.dart';
import '../../../data/wellness/check_in_reminders.dart';

/// Keeps the system's check-in reminders in step with the settings and
/// the day's check-in: set again whenever one of them changes, so saving
/// today's check-in takes today's reminder back, and turning the reminder,
/// the daily check-in or Wellness off takes them all back. Called once, at
/// the start of the app.
void keepCheckInReminderCurrent(ProviderContainer container) {
  // An earlier run may have left some set, and the focus can change on
  // another device in between: the first "none" takes them back too.
  var maybeSet = true;
  void apply(AsyncValue<List<DateTime>?> next) {
    if (!next.hasValue) return;
    final reminders = container.read(checkInRemindersProvider);
    final times = next.value;
    if (times == null) {
      if (maybeSet) reminders.cancelAll();
      maybeSet = false;
      return;
    }
    maybeSet = true;
    final l10n = container.read(appTextsProvider);
    reminders.schedule(
      times,
      title: l10n.ciRemindTitle,
      body: l10n.ciRemindBody,
    );
  }

  container
    ..listen(
      checkInReminderTimesProvider,
      (_, next) => apply(next),
      fireImmediately: true,
    )
    // Those already set are written again in the new language.
    ..listen(
      appLanguageProvider,
      (_, _) => apply(container.read(checkInReminderTimesProvider)),
    );
}
