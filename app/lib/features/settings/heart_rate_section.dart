import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../domain/cardio/heart_zones.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../heart_rate/heart_rate_source_page.dart';
import 'heart_zones_provider.dart';
import 'settings_text_dialog.dart';
import 'settings_widgets.dart';
import '../common/glass/glass.dart';

/// Settings → Heart rate: the zones used on the watch and during cardio
/// (docs/WATCH_APP.md §4, P3).
class HeartRateSection extends ConsumerWidget {
  const HeartRateSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final zones = ref.watch(heartZonesProvider);
    return SettingsGroup(
      label: l10n.heartRateTitle,
      children: [
        SettingsTile(
          key: const Key('settings_heart_source'),
          icon: Icons.favorite_outline,
          color: c.rd,
          tint: c.rdl,
          title: l10n.heartRateSourceTitle,
          value: switch (prefs.heartRateSource) {
            HeartRateSource.automatic => l10n.heartRateSourceAutomatic,
            HeartRateSource.watch => l10n.heartRateSourceWatch,
            HeartRateSource.strap =>
              prefs.strapName ?? l10n.heartRateSourceStrap,
            HeartRateSource.none => l10n.heartRateSourceNone,
          },
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HeartRateSourcePage(),
            ),
          ),
        ),
        SettingsTile(
          key: const Key('settings_heart_zones'),
          icon: Icons.monitor_heart_outlined,
          color: c.rd,
          tint: c.rdl,
          title: l10n.heartZonesTitle,
          subtitle: zones == null
              ? l10n.heartZonesUnknown
              : l10n.heartZonesZone2(_range(l10n, zones, 2)),
          value: HeartZones.parse(prefs.heartZones) == null
              ? l10n.heartZonesAutomatic
              : l10n.heartZonesManual,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const HeartZonesPage()),
          ),
        ),
        SwitchTile(
          key: const Key('settings_zone_alerts'),
          icon: Icons.vibration,
          color: c.ac,
          tint: c.acl,
          title: l10n.heartZoneAlerts,
          subtitle: l10n.heartZoneAlertsHint,
          value: prefs.zoneAlerts,
          onChanged: (on) =>
              ref.read(prefsProvider.notifier).set(AppPrefs.keyZoneAlerts, on),
        ),
        SwitchTile(
          key: const Key('settings_phase_haptics'),
          icon: Icons.vibration,
          color: c.ac,
          tint: c.acl,
          title: l10n.cardioPhaseHaptics,
          subtitle: l10n.cardioPhaseHapticsHint,
          value: prefs.phaseHaptics,
          onChanged: (on) => ref
              .read(prefsProvider.notifier)
              .set(AppPrefs.keyPhaseHaptics, on),
        ),
        SwitchTile(
          key: const Key('settings_phase_cues'),
          icon: Icons.campaign_outlined,
          color: c.ac,
          tint: c.acl,
          title: l10n.cardioPhaseCues,
          subtitle: l10n.cardioPhaseCuesHint,
          value: prefs.phaseCues,
          onChanged: (on) =>
              ref.read(prefsProvider.notifier).set(AppPrefs.keyPhaseCues, on),
        ),
      ],
    );
  }
}

/// `133–145 bpm`, `<133 bpm`, `172+ bpm`.
String _range(AppLocalizations l10n, HeartZones zones, int zone) =>
    switch (zones.rangeOf(zone)) {
      (null, final high?) => l10n.heartRateBelow('$high'),
      (final low?, null) => l10n.heartRateFrom('$low'),
      (final low?, final high?) => l10n.cardioRangeBpm(low, high - 1),
      _ => '',
    };

/// The five zones with their ranges, and what they are worked out from.
class HeartZonesPage extends ConsumerWidget {
  const HeartZonesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final zones = ref.watch(heartZonesProvider);
    final save = ref.read(prefsProvider.notifier).set;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.heartZonesTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32).underBars(context),
          children: [
            SettingsGroup(
              label: l10n.heartZonesTitle,
              children: [
                if (zones == null)
                  SettingsTile(
                    icon: Icons.info_outline,
                    title: l10n.heartZonesUnknown,
                    subtitle: l10n.heartZonesUnknownHint,
                  )
                else
                  for (var zone = 1; zone <= 5; zone++)
                    SettingsTile(
                      key: Key('heart_zone_$zone'),
                      icon: Icons.favorite,
                      color: _color(zone),
                      tint: _color(zone).withValues(alpha: 0.15),
                      title: l10n.heartZoneName(zone),
                      value: _range(l10n, zones, zone),
                    ),
              ],
            ),
            SettingsGroup(
              label: l10n.heartZonesFrom,
              children: [
                SettingsTile(
                  key: const Key('settings_birth_year'),
                  icon: Icons.cake_outlined,
                  color: c.ac,
                  tint: c.acl,
                  title: l10n.heartZonesBirthYear,
                  value: prefs.birthYear?.toString() ?? '–',
                  onTap: () => editSettingText(
                    context,
                    title: l10n.heartZonesBirthYear,
                    initial: prefs.birthYear?.toString(),
                    onSaved: (text) =>
                        save(AppPrefs.keyBirthYear, int.tryParse(text)),
                  ),
                ),
                SettingsTile(
                  key: const Key('settings_max_hr'),
                  icon: Icons.trending_up,
                  color: c.ac,
                  tint: c.acl,
                  title: l10n.heartZonesMax,
                  subtitle: l10n.heartZonesMaxHint,
                  value: prefs.maxHeartRate?.toString() ?? '–',
                  onTap: () => editSettingText(
                    context,
                    title: l10n.heartZonesMax,
                    initial: prefs.maxHeartRate?.toString(),
                    onSaved: (text) =>
                        save(AppPrefs.keyMaxHeartRate, int.tryParse(text)),
                  ),
                ),
                SettingsTile(
                  key: const Key('settings_own_zones'),
                  icon: Icons.tune,
                  color: c.ac,
                  tint: c.acl,
                  title: l10n.heartZonesOwn,
                  subtitle: l10n.heartZonesOwnHint,
                  value: prefs.heartZones ?? l10n.heartZonesAutomatic,
                  onTap: () => editSettingText(
                    context,
                    title: l10n.heartZonesOwn,
                    initial: prefs.heartZones,
                    keyboard: TextInputType.text,
                    onSaved: (text) => save(
                      AppPrefs.keyHeartZones,
                      HeartZones.parse(text)?.format(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Color _color(int zone) {
  final hex = heartZoneColors[zone - 1].substring(1);
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}
