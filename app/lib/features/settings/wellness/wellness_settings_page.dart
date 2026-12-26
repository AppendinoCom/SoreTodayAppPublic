import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/settings/profile_sections.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../wellness/wellness.dart' show goalText;
import '../focus/focus_sheet.dart';
import '../settings_widgets.dart';
import 'check_in_reminder_rows.dart';
import 'sleep_goal_sheet.dart';
import 'wellness_training_rows.dart';
import 'wellness_connections.dart';

/// Profile → Wellness: the switch over all of it, where the data comes
/// from, what Today and the Wellness tab show, the sleep goal and the
/// data (docs/WELLNESS.md §5.3). With Wellness off only the health sync
/// and the delete still do anything; the rest is greyed and keeps its last
/// setting. A row whose card has no data says what it needs.
///
/// Only the cards that exist have a row: Readiness on Today, Energy and
/// the biological age get theirs with their cards.
class WellnessSettingsPage extends ConsumerWidget {
  const WellnessSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = (ref.watch(prefsProvider).value ?? const AppPrefs()).wellness;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar(),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const Key('wellness_settings'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28).underBars(context),
          children: [
            _Title(on: prefs.active),
            const SizedBox(height: 16),
            _MasterCard(prefs: prefs),
            if (!prefs.active) ...[
              const SizedBox(height: 12),
              const SetUpWellnessCard(),
            ],
            const SizedBox(height: 22),
            SettingsGroup(
              label: l10n.wlGroupConnections,
              children: [
                HealthSyncRow(wellnessOn: prefs.active),
                if (prefs.active && ref.watch(allowWellnessShownProvider))
                  const AllowWellnessRow(),
                Dimmed(
                  when: !prefs.active,
                  child: DailyCheckInRow(on: prefs.dailyCheckIn),
                ),
                if (prefs.active) ...checkInReminderRows(prefs),
              ],
            ),
            Dimmed(
              when: !prefs.active,
              child: _CardRows(prefs: prefs),
            ),
            SettingsGroup(
              label: l10n.wlGroupData,
              children: const [DeleteWellnessRow()],
            ),
          ],
        ),
      ),
    );
  }
}

/// The large title, and under it "All of it in one place" or "Off".
class _Title extends StatelessWidget {
  const _Title({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.tabWellness,
              style: AppText.screenTitle.copyWith(color: c.tx),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            on ? l10n.wlPageOn : l10n.wlPageOff,
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

/// The switch over everything below, in a card of its own.
class _MasterCard extends ConsumerWidget {
  const _MasterCard({required this.prefs});

  final WellnessPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsCard(
      children: [
        if (!prefs.focus.showsWellnessSwitch)
          // A switch that cannot be turned off must not look like one
          // (docs/APP_FOCUS.md 1.1).
          SettingsTile(
            key: const Key('settings_wellness_focus_line'),
            icon: Icons.speed_rounded,
            color: c.acd,
            tint: c.acl,
            title: l10n.fcWellnessIsFocus,
            subtitle: l10n.fcWellnessIsFocusHint,
            trailing: Text(
              l10n.fcChange,
              style: AppText.bodySm.copyWith(
                color: c.acd,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () => showFocusSheet(context),
          )
        else
          SwitchTile(
            key: const Key('settings_wellness_master'),
            icon: Icons.speed_rounded,
            color: c.acd,
            tint: c.acl,
            title: l10n.tabWellness,
            subtitle: prefs.enabled
                ? l10n.wlMasterOnHint
                : l10n.wlMasterOffHint,
            value: prefs.enabled,
            onChanged: (on) => _turn(ref, on),
          ),
      ],
    );
  }

  Future<void> _turn(WidgetRef ref, bool on) async {
    await ref.read(prefsProvider.notifier).set(WellnessPrefs.keyEnabled, on);
    // On: the stored days catch up now rather than at the next start.
    if (on) await ref.read(wellnessSyncProvider).refresh();
  }
}

/// On Today, Training, On the Wellness tab and Sleep.
class _CardRows extends ConsumerWidget {
  const _CardRows({required this.prefs});

  final WellnessPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final connected = ref.watch(healthEnabledProvider).value ?? false;
    final hasDays =
        (ref.watch(wellnessDaysProvider).value ?? const []).isNotEmpty;
    final watch = connected || hasDays;
    final birthYear = ref.watch(prefsProvider).value?.birthYear;
    Widget toggle(
      Key key,
      IconData icon,
      Color color,
      Color tint,
      String title,
      String? hint,
      String prefKey,
      bool value,
    ) => SwitchTile(
      key: key,
      icon: icon,
      color: color,
      tint: tint,
      title: title,
      subtitle: hint,
      value: value,
      onChanged: (on) => ref.read(prefsProvider.notifier).set(prefKey, on),
    );
    final activityOnly = prefs.focus == AppFocus.wellness;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          label: l10n.wlGroupToday,
          children: [
            if (prefs.focus.showsReadinessOnToday)
              toggle(
                const Key('settings_wellness_readiness'),
                Icons.bolt_rounded,
                c.acd,
                c.acl,
                l10n.rdOnToday,
                l10n.rdOnTodayHint,
                WellnessPrefs.keyReadinessOnToday,
                prefs.readinessOnToday,
              ),
            toggle(
              const Key('settings_wellness_soreness'),
              Icons.fitness_center_rounded,
              c.acd,
              c.acl,
              l10n.wlSoreness,
              l10n.wlSorenessHint,
              WellnessPrefs.keySorenessOnToday,
              prefs.sorenessOnToday,
            ),
            if (prefs.focus.showsTodayExtras) ...[
              toggle(
                const Key('settings_wellness_tonight'),
                Icons.bedtime_rounded,
                c.pu,
                c.pul,
                l10n.wtTonightSetting,
                l10n.wtTonightSettingHint,
                WellnessPrefs.keyTonightShown,
                prefs.tonightShown,
              ),
              toggle(
                const Key('settings_wellness_activity'),
                Icons.directions_walk_rounded,
                c.gr,
                c.grl,
                l10n.wtActivitySetting,
                l10n.wtActivitySettingHint,
                WellnessPrefs.keyActivityShown,
                prefs.activityShown,
              ),
            ],
          ],
        ),
        if (prefs.focus.showsReadinessTraining)
          WellnessTrainingGroup(prefs: prefs),
        SettingsGroup(
          label: l10n.wlGroupTab,
          children: [
            toggle(
              const Key('settings_wellness_scores'),
              Icons.speed_rounded,
              c.acd,
              c.acl,
              l10n.wlScores,
              // Either the health store or the check-in is enough (§5.3).
              watch || prefs.dailyCheckIn
                  ? l10n.wlScoresHint
                  : l10n.slNeedsWatchOrCheckIn,
              WellnessPrefs.keyScores,
              prefs.scores,
            ),
            toggle(
              const Key('settings_wellness_energy'),
              Icons.local_fire_department_outlined,
              c.gr,
              c.grl,
              l10n.enEnergy,
              watch || prefs.dailyCheckIn ? null : l10n.enNeeds,
              WellnessPrefs.keyEnergyShown,
              prefs.energyShown,
            ),
            toggle(
              const Key('settings_wellness_sleep'),
              Icons.bedtime_outlined,
              c.pu,
              c.pul,
              l10n.wlSleep,
              watch || prefs.dailyCheckIn ? null : l10n.slNeedsWatchOrCheckIn,
              WellnessPrefs.keySleepShown,
              prefs.sleepShown,
            ),
            toggle(
              const Key('settings_wellness_load'),
              Icons.fitness_center_rounded,
              c.ex,
              c.exl,
              l10n.wlTrainingLoad,
              // Wellness focus logs no workouts of its own (APP_FOCUS 5.2).
              activityOnly ? l10n.wlShownWithActivity : l10n.wlTrainingLoadHint,
              WellnessPrefs.keyTrainingLoadShown,
              prefs.trainingLoadShown,
            ),
            toggle(
              const Key('settings_wellness_recovery'),
              Icons.accessibility_new_rounded,
              c.acd,
              c.acl,
              l10n.wlMuscleRecovery,
              activityOnly ? l10n.wlShownWithActivity : null,
              WellnessPrefs.keyMuscleRecoveryShown,
              prefs.muscleRecoveryShown,
            ),
            toggle(
              const Key('settings_wellness_check_in_shown'),
              Icons.check_rounded,
              c.bl,
              c.bll,
              l10n.enCheckInAndStress,
              prefs.dailyCheckIn
                  ? l10n.enCheckInAndStressHint
                  : l10n.enNeedsCheckIn,
              WellnessPrefs.keyCheckInShown,
              prefs.checkInShown,
            ),
            toggle(
              const Key('settings_wellness_biomarkers'),
              Icons.water_drop_outlined,
              c.acd,
              c.acl,
              l10n.wlBiomarkers,
              watch ? null : l10n.wlBodyWeightOnly,
              WellnessPrefs.keyBiomarkersShown,
              prefs.biomarkersShown,
            ),
            toggle(
              const Key('settings_wellness_biological_age'),
              Icons.cake_outlined,
              c.acd,
              c.acl,
              l10n.baTitle,
              // Sleep comes from a watch or the check-in (§9).
              !watch && !prefs.dailyCheckIn
                  ? l10n.baNeedsSleep
                  : birthYear == null
                  ? l10n.baNeedsBirthYearShort
                  : null,
              WellnessPrefs.keyBiologicalAgeShown,
              prefs.biologicalAgeShown,
            ),
          ],
        ),
        SettingsGroup(
          label: l10n.wlGroupSleep,
          children: [
            SettingsTile(
              key: const Key('settings_wellness_sleep_goal'),
              icon: Icons.bedtime_outlined,
              color: c.pu,
              tint: c.pul,
              title: l10n.wlSleepGoal,
              value: goalText(l10n, prefs.sleepGoalMinutes),
              onTap: () => _goal(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _goal(BuildContext context, WidgetRef ref) async {
    final minutes = await showSleepGoalSheet(
      context,
      current: prefs.sleepGoalMinutes,
    );
    if (minutes == null) return;
    await ref
        .read(prefsProvider.notifier)
        .set(WellnessPrefs.keySleepGoalMinutes, minutes);
  }
}
