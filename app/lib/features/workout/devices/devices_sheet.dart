import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/devices/workout_devices.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../heart_rate/heart_rate_source_page.dart';
import '../../program/editor/editor_parts.dart';
import '../watch/watch_state_provider.dart';
import 'heart_source_picker.dart';
import 'workout_devices_state.dart';

/// Devices: with the watch taking part and a strap remembered, first which one
/// the heart rate comes from ([HeartSourcePicker]); then one row per
/// device taking part in the workout, what it does for it, where it
/// stands in plain words, and the one thing that helps in that state
/// where the phone can do it. Follows the devices live.
Future<void> showDevicesSheet(
  BuildContext context, {
  required String workoutId,
  required DateTime startedAt,
}) => showEditorSheet<void>(
  context,
  (context) => DevicesTicker(
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final devices = workoutDevicesOf(
          ref,
          workoutId: workoutId,
          startedAt: startedAt,
        );
        final strap = devices
            .where((d) => d.kind == DeviceKind.strap)
            .firstOrNull;
        final hasWatch = devices.any((d) => d.kind == DeviceKind.watch);
        final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
        // A remembered strap is offered even while the heart rate comes
        // from the watch alone and the strap is not connected: picking it
        // connects it.
        final hasStrap = strap != null || prefs.strapId != null;
        final l10n = AppLocalizations.of(context);
        return SheetForm(
          title: l10n.devicesTitle,
          children: [
            if (hasWatch && hasStrap)
              HeartSourcePicker(
                workoutId: workoutId,
                strapName: strap?.name ?? prefs.strapName ?? l10n.strapTitle,
              ),
            for (final device in devices) DeviceRow(device: device),
          ],
        );
      },
    ),
  ),
);

class DeviceRow extends ConsumerStatefulWidget {
  const DeviceRow({required this.device, super.key});

  final WorkoutDevice device;

  @override
  ConsumerState<DeviceRow> createState() => _DeviceRowState();
}

class _DeviceRowState extends ConsumerState<DeviceRow> {
  /// What came of "Open on watch"; `null` before it is tapped.
  bool? _opened;

  WorkoutDevice get _device => widget.device;
  bool get _isWatch => _device.kind == DeviceKind.watch;

  Future<void> _openOnWatch() async {
    final opened = await ref.read(watchChannelProvider).startWatchApp();
    if (mounted) setState(() => _opened = opened);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = _device.state;
    final color = switch (_device.signal) {
      DeviceSignal.live => c.gr,
      DeviceSignal.trouble => c.am,
      DeviceSignal.off => c.mu,
    };
    final hint = _hint(l10n, state);
    final facts = [
      if (_device.heartRate case final bpm?) l10n.devicesBpm(bpm),
      if (_device.battery case final percent?) l10n.devicesBattery(percent),
    ];
    return Padding(
      key: ValueKey('device_${_device.kind.name}'),
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _isWatch ? Icons.watch_outlined : Icons.monitor_heart_outlined,
            color: c.tx,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isWatch
                            ? l10n.devicesWatch
                            : _device.name ?? l10n.strapTitle,
                        style: AppText.cardTitle.copyWith(color: c.tx),
                      ),
                    ),
                    _StateWord(text: _stateWord(l10n, state), color: color),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [_uses(l10n), ...facts].join(' · '),
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      hint,
                      style: AppText.bodySm.copyWith(color: c.tx),
                    ),
                  ),
                ?_action(l10n, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _uses(AppLocalizations l10n) => _isWatch
      ? (_device.heartRate == null
            ? l10n.devicesWatchUses
            : l10n.devicesWatchUsesHeart)
      : (_device.sendsToWatch
            ? l10n.devicesStrapUsesWatch
            : l10n.devicesStrapUses);

  Widget? _action(AppLocalizations l10n, DeviceState state) {
    if (_isWatch) {
      if (state != DeviceState.notOpen && state != DeviceState.notResponding) {
        return null;
      }
      final opened = _opened;
      return _ActionLine(
        label: l10n.devicesOpenOnWatch,
        note: opened == null
            ? null
            : opened
            ? l10n.devicesOpenAsked
            : l10n.devicesOpenFailed,
        onTap: _openOnWatch,
      );
    }
    if (state == DeviceState.live) return null;
    return _ActionLine(
      label: l10n.devicesStrapSettings,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const HeartRateSourcePage()),
      ),
    );
  }
}

String _stateWord(AppLocalizations l10n, DeviceState state) => switch (state) {
  DeviceState.live => l10n.devicesLive,
  DeviceState.notResponding => l10n.devicesNotResponding,
  DeviceState.notOpen => l10n.devicesNotOpen,
  DeviceState.connecting => l10n.devicesConnecting,
  DeviceState.noHeartRate => l10n.devicesNoHeartRate,
  DeviceState.lost => l10n.devicesLost,
};

String? _hint(AppLocalizations l10n, DeviceState state) => switch (state) {
  DeviceState.notResponding => l10n.devicesNotRespondingHint,
  DeviceState.notOpen => l10n.devicesNotOpenHint,
  DeviceState.noHeartRate => l10n.devicesNoHeartRateHint,
  DeviceState.lost => l10n.devicesLostHint,
  DeviceState.live || DeviceState.connecting => null,
};

class _StateWord extends StatelessWidget {
  const _StateWord({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(text, style: AppText.bodySm.copyWith(color: context.c.tx)),
    ],
  );
}

class _ActionLine extends StatelessWidget {
  const _ActionLine({required this.label, required this.onTap, this.note});

  final String label;
  final VoidCallback onTap;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 40),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onTap,
            child: Text(label),
          ),
          if (note != null)
            Text(note!, style: AppText.bodySm.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}
