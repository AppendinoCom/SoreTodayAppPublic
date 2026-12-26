import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/workout_reminders.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import 'settings_widgets.dart';
import '../common/notice/notice.dart';

/// The week plan, the workout reminder and keeping the screen on.
class ReminderSection extends ConsumerWidget {
  const ReminderSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final minutes = prefs.reminderMinutes;
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return SettingsGroup(
      label: l10n.remindGroup,
      children: [
        SettingsTile(
          key: const Key('settings_week_plan'),
          icon: Icons.calendar_month_rounded,
          color: c.acd,
          tint: c.acl,
          title: l10n.weekPlanTitle,
          subtitle: l10n.remindWeekPlanHint,
          onTap: () => context.push(weekPlanRoute),
        ),
        SwitchTile(
          key: const Key('settings_workout_reminder'),
          icon: Icons.notifications_none_rounded,
          color: c.bl,
          tint: c.bll,
          title: l10n.remindWorkout,
          subtitle: l10n.remindWorkoutHint,
          value: prefs.workoutReminder,
          onChanged: (on) => _turn(context, ref, on),
        ),
        Dimmed(
          when: !prefs.workoutReminder,
          child: SettingsTile(
            key: const Key('settings_reminder_time'),
            icon: Icons.schedule_rounded,
            color: c.bl,
            tint: c.bll,
            title: l10n.remindTime,
            value: MaterialLocalizations.of(context).formatTimeOfDay(
              time,
              alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                context,
              ),
            ),
            onTap: () => _pickTime(context, ref, time),
          ),
        ),
        SwitchTile(
          key: const Key('settings_keep_awake'),
          icon: Icons.light_mode_outlined,
          color: c.am,
          tint: c.aml,
          title: l10n.remindKeepAwake,
          subtitle: l10n.remindKeepAwakeHint,
          value: prefs.keepScreenAwake,
          onChanged: (on) => ref
              .read(prefsProvider.notifier)
              .set(AppPrefs.keyKeepScreenAwake, on),
        ),
      ],
    );
  }

  /// Turns the reminder on only once the system lets the app notify; the
  /// question is asked here, when it makes sense to the lifter.
  Future<void> _turn(BuildContext context, WidgetRef ref, bool on) async {
    final prefs = ref.read(prefsProvider.notifier);
    if (!on) return prefs.set(AppPrefs.keyWorkoutReminder, false);
    final notices = Notices.of(context);
    final denied = AppLocalizations.of(context).remindDenied;
    final allowed = await ref
        .read(workoutRemindersProvider)
        .requestPermission();
    if (allowed) return prefs.set(AppPrefs.keyWorkoutReminder, true);
    notices.error(denied);
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    TimeOfDay time,
  ) async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked == null) return;
    await ref
        .read(prefsProvider.notifier)
        .set(AppPrefs.keyReminderMinutes, picked.hour * 60 + picked.minute);
  }
}
