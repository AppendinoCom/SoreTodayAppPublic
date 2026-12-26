import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/profile_sections.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import 'choice_tile.dart';
import 'language/language_page.dart';
import 'week_leftover_tile.dart';
import 'rest_sound_notice.dart';
import 'settings_labels.dart';
import 'settings_widgets.dart';

/// Saves one setting by its storage key.
void _save(WidgetRef ref, String key, Object? value) =>
    ref.read(prefsProvider.notifier).set(key, value);

/// Theme and language.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsGroup(
      label: l10n.settingsGroupAppearance,
      children: [
        ChoiceTile<AppThemeMode>(
          icon: Icons.contrast_rounded,
          color: c.bl,
          tint: c.bll,
          title: l10n.settingsTheme,
          values: AppThemeMode.values,
          selected: prefs.themeMode,
          labelOf: (mode) => themeLabel(l10n, mode),
          onChanged: (mode) => _save(ref, AppPrefs.keyThemeMode, mode.name),
        ),
        LanguageTile(prefs: prefs),
      ],
    );
  }
}

class UnitsSection extends ConsumerWidget {
  const UnitsSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsGroup(
      label: l10n.settingsGroupUnits,
      children: [
        ChoiceTile<WeightUnit>(
          icon: Icons.scale_rounded,
          color: c.am,
          tint: c.aml,
          title: l10n.settingsWeightUnit,
          values: WeightUnit.values,
          selected: prefs.weightUnit,
          labelOf: (unit) => unitLabel(l10n, unit),
          hint: l10n.settingsUnitHint,
          onChanged: (unit) => _save(ref, AppPrefs.keyWeightUnit, unit.name),
        ),
        if (prefs.focus.showsWorkoutUnits)
          ChoiceTile<SuggestedWeightStep>(
            icon: Icons.straighten_rounded,
            color: c.am,
            tint: c.aml,
            title: l10n.settingsWeightStep,
            values: SuggestedWeightStep.values,
            selected: prefs.weightStep,
            labelOf: (step) => weightStepLabel(l10n, prefs.weightUnit, step),
            hint: l10n.settingsWeightStepHint,
            onChanged: (step) => _save(ref, AppPrefs.keyWeightStep, step.name),
          ),
        ChoiceTile<DistanceUnit>(
          icon: Icons.directions_run_rounded,
          color: c.gr,
          tint: c.grl,
          title: l10n.settingsDistanceUnit,
          values: DistanceUnit.values,
          selected: prefs.distanceUnit,
          labelOf: (unit) => switch (unit) {
            DistanceUnit.km => l10n.settingsDistanceKm,
            DistanceUnit.mi => l10n.settingsDistanceMi,
          },
          hint: l10n.settingsDistanceHint,
          onChanged: (unit) => _save(ref, AppPrefs.keyDistanceUnit, unit.name),
        ),
        if (prefs.focus.showsWorkoutUnits) ...[
          SwitchTile(
            key: const Key('settings_track_effort'),
            icon: Icons.speed_rounded,
            color: c.rd,
            tint: c.rdl,
            title: l10n.settingsTrackEffort,
            subtitle: prefs.trackEffort
                ? l10n.settingsTrackEffortOn
                : l10n.settingsTrackEffortOff,
            value: prefs.trackEffort,
            onChanged: (on) => _save(ref, AppPrefs.keyTrackEffort, on),
          ),
          if (prefs.trackEffort)
            ChoiceTile<EffortScale>(
              icon: Icons.battery_5_bar_rounded,
              color: c.rd,
              tint: c.rdl,
              title: l10n.settingsEffortScale,
              values: EffortScale.values,
              selected: prefs.effortScale,
              labelOf: (scale) => switch (scale) {
                EffortScale.rir => l10n.settingsEffortRir,
                EffortScale.rpe => l10n.settingsEffortRpe,
              },
              hint: l10n.settingsEffortHint,
              onChanged: (scale) =>
                  _save(ref, AppPrefs.keyEffortScale, scale.name),
            ),
        ],
      ],
    );
  }
}

/// The rest timer; its details grey out while it is off.
class TimerSection extends ConsumerWidget {
  const TimerSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final isOff = !prefs.timerEnabled;
    return SettingsGroup(
      label: l10n.settingsGroupTimer,
      children: [
        SwitchTile(
          icon: Icons.timer_outlined,
          color: c.ac,
          tint: c.acl,
          title: l10n.settingsTimerEnabled,
          subtitle: isOff
              ? l10n.settingsTimerEnabledOff
              : l10n.settingsTimerEnabledOn,
          value: prefs.timerEnabled,
          onChanged: (on) => _save(ref, AppPrefs.keyTimerEnabled, on),
        ),
        for (final detail in _details(context, ref))
          Dimmed(when: isOff, child: detail),
      ],
    );
  }

  /// What only matters while the timer is on.
  List<Widget> _details(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return [
      ChoiceTile<TimerStyle>(
        icon: Icons.picture_in_picture_alt_rounded,
        color: c.ac,
        tint: c.acl,
        title: l10n.settingsTimerStyle,
        values: TimerStyle.values,
        selected: prefs.timerStyle,
        labelOf: (style) => timerStyleLabel(l10n, style),
        hint: timerStyleHint(l10n, prefs.timerStyle),
        onChanged: (style) => _save(ref, AppPrefs.keyTimerStyle, style.name),
      ),
      ChoiceTile<TimerBeep>(
        icon: Icons.volume_up_rounded,
        color: c.ac,
        tint: c.acl,
        title: l10n.settingsTimerBeep,
        values: TimerBeep.values,
        selected: prefs.timerBeep,
        labelOf: (beep) => timerBeepLabel(l10n, beep),
        hint: timerBeepHint(l10n, prefs.timerBeep),
        onChanged: (beep) => _save(ref, AppPrefs.keyTimerBeep, beep.name),
      ),
      if (prefs.timerBeep != TimerBeep.off) const RestSoundNotice(),
      if (prefs.timerBeep != TimerBeep.off)
        SwitchTile(
          icon: Icons.music_note_rounded,
          color: c.ac,
          tint: c.acl,
          title: l10n.settingsTimerLowersAudio,
          subtitle: l10n.settingsTimerLowersAudioHint,
          value: prefs.timerLowersAudio,
          onChanged: (on) => _save(ref, AppPrefs.keyTimerLowersAudio, on),
        ),
      SwitchTile(
        icon: Icons.vibration_rounded,
        color: c.ac,
        tint: c.acl,
        title: l10n.settingsTimerVibration,
        subtitle: l10n.settingsTimerVibrationHint,
        value: prefs.timerVibration,
        onChanged: (on) => _save(ref, AppPrefs.keyTimerVibration, on),
      ),
    ];
  }
}

class WorkoutSection extends ConsumerWidget {
  const WorkoutSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsGroup(
      label: l10n.settingsGroupWorkout,
      children: [
        SwitchTile(
          icon: Icons.playlist_add_rounded,
          color: c.gr,
          tint: c.grl,
          title: l10n.settingsExtraSets,
          subtitle: l10n.settingsExtraSetsHint,
          value: prefs.allowExtraSets,
          onChanged: (on) => _save(ref, AppPrefs.keyAllowExtraSets, on),
        ),
        SwitchTile(
          icon: Icons.trending_up_rounded,
          color: c.am,
          tint: c.aml,
          title: l10n.settingsProgressTips,
          subtitle: l10n.settingsProgressTipsHint,
          value: prefs.showProgressTips,
          onChanged: (on) => _save(ref, AppPrefs.keyShowProgressTips, on),
        ),
      ],
    );
  }
}

/// The plates calculator and the way to its bars and plates.
class PlatesSection extends ConsumerWidget {
  const PlatesSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final plates = prefs.plates;
    return SettingsGroup(
      label: l10n.settingsGroupPlates,
      children: [
        SwitchTile(
          icon: Icons.calculate_outlined,
          color: c.bl,
          tint: c.bll,
          title: l10n.settingsPlatesCalculator,
          subtitle: l10n.settingsPlatesCalculatorHint,
          value: prefs.showPlatesCalculator,
          onChanged: (on) => _save(ref, AppPrefs.keyShowPlatesCalculator, on),
        ),
        Dimmed(
          when: !prefs.showPlatesCalculator,
          child: SettingsTile(
            icon: Icons.fitness_center_rounded,
            color: c.bl,
            tint: c.bll,
            title: l10n.settingsPlatesConfig,
            subtitle: l10n.settingsPlatesSummary(
              weightLabel(l10n, prefs.weightUnit, plates.barWeight),
              plates.plates.length,
            ),
            onTap: () => context.push(platesSettingsRoute),
          ),
        ),
      ],
    );
  }
}

class ProgramSection extends ConsumerWidget {
  const ProgramSection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsGroup(
      label: l10n.settingsGroupProgram,
      children: [
        SwitchTile(
          icon: Icons.calendar_view_week_rounded,
          color: c.pu,
          tint: c.pul,
          title: l10n.settingsShowSchedule,
          subtitle: l10n.settingsShowScheduleHint,
          value: prefs.showSchedule,
          onChanged: (on) => _save(ref, AppPrefs.keyShowSchedule, on),
        ),
        const WeekLeftoverTile(),
      ],
    );
  }
}
