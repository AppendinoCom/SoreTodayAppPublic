import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../wellness/wellness.dart'
    show checkInReminderTime, turnCheckInReminder;
import '../settings_widgets.dart';

/// Profile → Wellness: the check-in reminder and its time, under the daily
/// check-in (docs/APP_FOCUS.md decision 1, 5.2), as two rows of the card.
/// Shown while Wellness is active, in Workouts + Wellness and in Wellness
/// focus; greyed while the daily check-in is off, when it never goes off.
List<Widget> checkInReminderRows(WellnessPrefs prefs) => [
  Dimmed(
    when: !prefs.dailyCheckIn,
    child: CheckInReminderRow(prefs: prefs),
  ),
  Dimmed(
    when: !prefs.dailyCheckIn || !prefs.checkInReminder,
    child: _TimeRow(minutes: prefs.checkInReminderMinutes),
  ),
];

/// The switch of the check-in reminder.
class CheckInReminderRow extends ConsumerWidget {
  const CheckInReminderRow({required this.prefs, super.key});

  final WellnessPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SwitchTile(
      key: const Key('settings_check_in_reminder'),
      icon: Icons.notifications_none_rounded,
      color: c.acd,
      tint: c.acl,
      title: l10n.ciRemindRow,
      subtitle: prefs.dailyCheckIn
          ? l10n.ciRemindHint
          : l10n.ciRemindNeedsCheckIn,
      value: prefs.checkInReminder,
      onChanged: (on) => _turn(context, ref, on),
    );
  }

  /// As the workout reminder: a refused permission says where to allow it.
  Future<void> _turn(BuildContext context, WidgetRef ref, bool on) async {
    final notices = Notices.of(context);
    final denied = AppLocalizations.of(context).remindDenied;
    if (!await turnCheckInReminder(ref, on: on)) notices.error(denied);
  }
}

/// When the check-in reminder goes off; 8:00 until changed.
class _TimeRow extends ConsumerWidget {
  const _TimeRow({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsTile(
      key: const Key('settings_check_in_reminder_time'),
      icon: Icons.schedule_rounded,
      color: c.acd,
      tint: c.acl,
      title: l10n.remindTime,
      value: checkInReminderTime(context, minutes),
      onTap: () => _pickTime(context, ref, minutes),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    int minutes,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return;
    await ref
        .read(prefsProvider.notifier)
        .set(
          WellnessPrefs.keyCheckInReminderMinutes,
          picked.hour * 60 + picked.minute,
        );
  }
}
