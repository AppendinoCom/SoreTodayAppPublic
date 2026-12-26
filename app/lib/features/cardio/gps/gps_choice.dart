import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/gps_providers.dart';
import '../../../data/notification_permission.dart';
import '../../../domain/cardio/cardio_modality.dart';
import '../../../domain/cardio/gps/location_source.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The text that explains a location [access] the app cannot record with;
/// `null` when it can.
String? accessProblem(AppLocalizations l10n, LocationAccess access) =>
    switch (access) {
      LocationAccess.granted => null,
      LocationAccess.notAsked => l10n.gpsAskFailed,
      LocationAccess.reduced => l10n.gpsReduced,
      LocationAccess.denied => l10n.gpsDenied,
      LocationAccess.servicesOff => l10n.gpsServicesOff,
    };

/// "Track with GPS" before an outdoor session starts: remembered per
/// modality. Turning it on the first time asks for location while the app
/// is in use, with one line of why; when the answer does not allow a
/// route, it says why and offers Settings or logging by hand.
class GpsChoice extends ConsumerStatefulWidget {
  const GpsChoice({required this.modality, required this.onChanged, super.key});

  final CardioModality modality;

  /// Whether the session will record with GPS, as it is settled.
  final ValueChanged<bool> onChanged;

  @override
  ConsumerState<GpsChoice> createState() => _GpsChoiceState();
}

class _GpsChoiceState extends ConsumerState<GpsChoice> {
  LocationAccess? _problem;
  bool _on = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  /// On again when it was on last time, if the access still allows it.
  /// Reading the access asks nothing and reads no location.
  Future<void> _restore() async {
    final prefs = await ref.read(gpsPrefsProvider.future);
    if (!prefs.tracks(widget.modality)) return;
    final access = await ref.read(locationSourceProvider).access();
    if (!mounted) return;
    _settle(access == LocationAccess.granted, access);
  }

  void _settle(bool on, LocationAccess? access) {
    setState(() {
      _on = on;
      _problem = access == LocationAccess.granted ? null : access;
    });
    widget.onChanged(on);
  }

  Future<void> _toggle(bool on) async {
    final prefs = ref.read(gpsPrefsProvider.notifier);
    final current = await ref.read(gpsPrefsProvider.future);
    if (!on) {
      _settle(false, null);
      await prefs.save(current.withTracking(widget.modality, false));
      return;
    }
    setState(() => _asking = true);
    final source = ref.read(locationSourceProvider);
    var access = await source.access();
    if (access == LocationAccess.notAsked) {
      access = await source.requestAccess();
    }
    final granted = access == LocationAccess.granted;
    if (granted) await _askForRecordingNotice();
    if (!mounted) return;
    setState(() => _asking = false);
    _settle(granted, access);
    await prefs.save(current.withTracking(widget.modality, true));
  }

  /// Android shows a running recording as a notification, and only when the
  /// app may notify; iOS has its own sign for it. A refusal changes nothing
  /// about the recording.
  Future<void> _askForRecordingNotice() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final permission = ref.read(notificationPermissionProvider);
    if (!await permission.isGranted()) await permission.request();
  }

  Future<void> _byHand() async {
    final current = await ref.read(gpsPrefsProvider.future);
    _settle(false, null);
    await ref
        .read(gpsPrefsProvider.notifier)
        .save(current.withTracking(widget.modality, false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final problem = _problem;
    final autoPause = ref.watch(gpsPrefsProvider).value?.autoPause ?? true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SwitchRow(
          switchKey: const Key('gps_track'),
          icon: Icons.gps_fixed_rounded,
          iconColor: c.ac,
          title: l10n.gpsTrack,
          style: AppText.cardTitleSm,
          value: _on,
          onChanged: _asking ? null : _toggle,
        ),
        if (problem == null && !_on)
          Text(l10n.gpsTrackWhy, style: AppText.caption.copyWith(color: c.mu)),
        if (_on)
          _SwitchRow(
            switchKey: const Key('gps_auto_pause'),
            icon: Icons.motion_photos_pause_outlined,
            iconColor: c.mu,
            title: l10n.gpsAutoPause,
            style: AppText.secondary,
            value: autoPause,
            onChanged: (on) async {
              final current = await ref.read(gpsPrefsProvider.future);
              await ref
                  .read(gpsPrefsProvider.notifier)
                  .save(current.copyWith(autoPause: on));
            },
          ),
        if (problem != null)
          GpsProblem(
            text: accessProblem(l10n, problem)!,
            onSettings: problem == LocationAccess.notAsked
                ? null
                : () => ref.read(locationSourceProvider).openSettings(),
            onByHand: _byHand,
          ),
      ],
    );
  }
}

/// A switch with an icon and a title, inside the panel's own colour (a
/// list tile would paint its ink under it).
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.switchKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.style,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final TextStyle style;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: iconColor),
      const SizedBox(width: 10),
      Expanded(child: Text(title, style: style)),
      Switch.adaptive(key: switchKey, value: value, onChanged: onChanged),
    ],
  );
}

/// Why GPS cannot record, with the ways out.
class GpsProblem extends StatelessWidget {
  const GpsProblem({
    required this.text,
    this.onSettings,
    this.onByHand,
    super.key,
  });

  final String text;
  final VoidCallback? onSettings;
  final VoidCallback? onByHand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Container(
      key: const Key('gps_problem'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AppText.secondary.copyWith(color: c.tx)),
          Wrap(
            spacing: 4,
            children: [
              if (onSettings != null)
                TextButton(
                  key: const Key('gps_open_settings'),
                  onPressed: onSettings,
                  child: Text(l10n.gpsOpenSettings),
                ),
              if (onByHand != null)
                TextButton(
                  key: const Key('gps_by_hand'),
                  onPressed: onByHand,
                  child: Text(l10n.gpsByHand),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
