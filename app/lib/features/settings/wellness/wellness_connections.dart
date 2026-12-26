import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/account/account_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/health/health_store.dart';
import '../../../domain/sync/erased_part.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../settings_widgets.dart';

/// The switch that connects the app to the phone's health store (Apple
/// Health, Health Connect), off by default; turning it on asks for access.
/// It writes workouts and body weight whatever Wellness says, so it works
/// with Wellness off too (docs/WELLNESS.md §5.3). In Wellness focus it
/// asks for reads only and says so; the writes are asked for once, when
/// there is first something to write (docs/APP_FOCUS.md decision 7).
class HealthSyncRow extends ConsumerWidget {
  const HealthSyncRow({required this.wellnessOn, super.key});

  final bool wellnessOn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final on = ref.watch(healthEnabledProvider).value ?? false;
    final availability = ref.watch(healthAvailabilityProvider).value;
    final usable = availability == HealthAvailability.available;
    final focus = ref.watch(prefsProvider).value?.focus ?? AppFocus.workouts;
    return Dimmed(
      when: !usable && !on,
      child: SwitchTile(
        key: const Key('settings_health'),
        icon: Icons.favorite_border_rounded,
        color: c.rd,
        tint: c.rdl,
        title: l10n.healthSync(healthStoreName(l10n)),
        subtitle: switch (availability) {
          HealthAvailability.unavailable => l10n.healthUnavailable,
          HealthAvailability.needsInstall => l10n.healthNeedsInstall,
          _ when !healthWritesAskedOnConnect(focus) => l10n.wlSyncHintWellness,
          _ => wellnessOn ? l10n.wlSyncHint : l10n.wlSyncHintOff,
        },
        value: on,
        onChanged: (value) => _turn(context, ref, value, usable),
      ),
    );
  }

  Future<void> _turn(
    BuildContext context,
    WidgetRef ref,
    bool on,
    bool usable,
  ) async {
    final health = ref.read(healthSwitchProvider);
    if (!on) return health.turnOff();
    if (!usable) return;
    final notices = Notices.of(context);
    final l10n = AppLocalizations.of(context);
    final denied = l10n.healthDenied(healthStoreName(l10n));
    if (await health.turnOn()) return;
    notices.error(denied);
  }
}

/// Whether the row that asks for the sleep and heart data shows: the
/// integration is on and usable, and the question was never asked on this
/// phone (docs/WELLNESS.md §1.6).
final allowWellnessShownProvider = Provider<bool>((ref) {
  final on = ref.watch(healthEnabledProvider).value ?? false;
  final usable =
      ref.watch(healthAvailabilityProvider).value ==
      HealthAvailability.available;
  // Unknown until read: no row rather than one that flickers away.
  final asked = ref.watch(wellnessAccessAskedProvider).value ?? true;
  return on && usable && !asked;
});

/// Asks for the sleep and heart data, for a lifter who connected before
/// Wellness read them. Goes away after one tap: Apple Health never says
/// what was granted.
class AllowWellnessRow extends ConsumerWidget {
  const AllowWellnessRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void allow() => ref.read(healthSwitchProvider).allowWellness();
    return SettingsTile(
      key: const Key('settings_wellness_allow'),
      icon: Icons.bedtime_outlined,
      color: Colors.transparent,
      tint: Colors.transparent,
      title: l10n.wellnessAllow,
      subtitle: l10n.wellnessAllowHint,
      onTap: allow,
      trailing: OutlinedButton(
        onPressed: allow,
        style: OutlinedButton.styleFrom(
          // The theme's buttons fill the width; this one sits in a row.
          minimumSize: const Size(0, 36),
          visualDensity: VisualDensity.compact,
          shape: const StadiumBorder(),
        ),
        child: Text(l10n.wlAllowAction),
      ),
    );
  }
}

/// What *Delete wellness data* would remove: `90 days and 30 check-ins
/// stored`, one of the two, or *Nothing stored*.
String storedText(
  AppLocalizations l10n, {
  required int days,
  required int checkIns,
}) {
  if (checkIns == 0) return l10n.wellnessDeleteHint(days);
  final answers = l10n.wlCheckInsCount(checkIns);
  if (days == 0) return l10n.wlStoredOne(answers);
  return l10n.wlStoredBoth(l10n.wlDaysCount(days), answers);
}

/// Deletes every wellness day, check-in and day's answer to the Readiness
/// offer stored on this phone, after a confirmation.
/// There with Wellness and the integration off too: the days stay when
/// either goes off.
class DeleteWellnessRow extends ConsumerWidget {
  const DeleteWellnessRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = ref.watch(wellnessDaysProvider).value?.length ?? 0;
    final checkIns = ref.watch(checkInsProvider).value?.length ?? 0;
    // The day's answers to the Readiness offer carry its score and band.
    final answers = ref.watch(prefsProvider).value?.wellness.planAnswers;
    final count = days + checkIns + (answers?.settingsKeys.length ?? 0);
    return Dimmed(
      when: count == 0,
      child: SettingsTile(
        key: const Key('settings_wellness_delete'),
        icon: Icons.delete_outline_rounded,
        color: c.rd,
        tint: c.rdl,
        titleColor: c.rd,
        title: l10n.wellnessDelete,
        subtitle: storedText(l10n, days: days, checkIns: checkIns),
        onTap: count == 0 ? null : () => _delete(context, ref),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wellnessDeleteTitle),
        content: Text(l10n.wellnessDeleteBody(healthStoreName(l10n))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            key: const Key('confirm_delete_wellness'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: c.rd),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    // The row under it says nothing is stored any more: no notice.
    await ref.read(wellnessRepositoryProvider).deleteAll();
    await ref.read(checkInRepositoryProvider).deleteAll();
    final answers = (await ref.read(prefsProvider.future)).wellness.planAnswers;
    await ref.read(prefsProvider.notifier).setAll({
      for (final key in answers.settingsKeys) key: null,
    });
    await ref.read(erasureStoreProvider).owe({ErasedPart.wellness});
  }
}

/// The morning check-in on or off (docs/WELLNESS.md §5.3), off until
/// chosen.
class DailyCheckInRow extends ConsumerWidget {
  const DailyCheckInRow({required this.on, super.key});

  final bool on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SwitchTile(
      key: const Key('settings_wellness_check_in'),
      icon: Icons.check_rounded,
      color: c.acd,
      tint: c.acl,
      title: l10n.wlDailyCheckIn,
      subtitle: l10n.wlDailyCheckInHint,
      value: on,
      onChanged: (value) => ref
          .read(prefsProvider.notifier)
          .set(WellnessPrefs.keyDailyCheckIn, value),
    );
  }
}

/// With Wellness off: the guide that turns it on step by step (board P3).
class SetUpWellnessCard extends StatelessWidget {
  const SetUpWellnessCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.wlSetUpBody(healthStoreName(l10n)),
                style: AppText.bodySm.copyWith(color: c.tx),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('settings_wellness_set_up'),
                onPressed: () => context.push(wellnessGuideRoute),
                child: Text(l10n.wlSetUp),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.wlSetUpNote,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
