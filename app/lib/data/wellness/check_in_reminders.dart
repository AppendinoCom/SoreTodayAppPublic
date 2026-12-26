import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/wellness/check_in_reminder.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../prefs_provider.dart';
import '../providers.dart';
import '../workout_reminders.dart';
import 'check_in_repository.dart';

/// The system notifications of the check-in reminder (docs/APP_FOCUS.md
/// decision 1): the workout reminder's machinery, with ids and a channel
/// of its own.
final checkInRemindersProvider = Provider<WorkoutReminders>(
  (ref) =>
      DeviceWorkoutReminders(firstId: 5200, channelId: 'check_in_reminder'),
);

/// When the check-in reminder should go off in the days ahead, soonest
/// first; `null` while it is not scheduled ([checkInReminderTimes]). Read
/// again whenever a check-in is saved, so today's goes once it is done.
final checkInReminderTimesProvider = StreamProvider<List<DateTime>?>((
  ref,
) async* {
  // Only what the rule reads; a change elsewhere in the settings sets
  // nothing again.
  ref.watch(
    prefsProvider.select(
      (prefs) => prefs.whenData(
        (prefs) => (
          prefs.wellnessActive,
          prefs.wellness.dailyCheckIn,
          prefs.wellness.checkInReminder,
          prefs.wellness.checkInReminderMinutes,
          (prefs.wellness.checkInSkipped.toList()..sort()).join(','),
        ),
      ),
    ),
  );
  final prefs = ref.read(prefsProvider).value?.wellness;
  if (prefs == null) {
    yield null;
    return;
  }
  final checkIns = ref.watch(checkInRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<List<DateTime>?> load() async {
    final now = clock();
    return checkInReminderTimes(
      prefs,
      now: now,
      answeredToday: await checkIns.forDay(CalendarDay.of(now)) != null,
    );
  }

  final first = await load();
  yield first;
  if (first == null) return;
  await for (final _ in checkIns.changes()) {
    yield await load();
  }
});
