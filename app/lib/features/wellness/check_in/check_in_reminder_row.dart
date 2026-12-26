import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_reminders.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';

/// The check-in reminder's time as the phone writes times: *8:00 AM* or
/// *08:00*.
String checkInReminderTime(BuildContext context, int minutes) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Turns the check-in reminder on or off. On is kept only once the system
/// lets the app notify, asked here as for the workout reminder; `false`
/// when it said no, and the switch stays off.
Future<bool> turnCheckInReminder(WidgetRef ref, {required bool on}) async {
  final prefs = ref.read(prefsProvider.notifier);
  if (on && !await ref.read(checkInRemindersProvider).requestPermission()) {
    return false;
  }
  await prefs.set(WellnessPrefs.keyCheckInReminder, on);
  return true;
}

/// O5's switch, *Remind me at 8:00 AM* (docs/APP_FOCUS.md decision 1),
/// off by default. A refused permission leaves it off without a word: the
/// first start is no place for an error.
class CheckInReminderCard extends ConsumerWidget {
  const CheckInReminderCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = (ref.watch(prefsProvider).value ?? const AppPrefs()).wellness;
    final time = checkInReminderTime(context, prefs.checkInReminderMinutes);
    return StatsCard(
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ciRemindAt(time),
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.ciRemindHint,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              key: const Key('ob_check_in_reminder'),
              value: prefs.checkInReminder,
              onChanged: (on) => turnCheckInReminder(ref, on: on),
            ),
          ],
        ),
      ),
    );
  }
}
