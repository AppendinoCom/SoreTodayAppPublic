import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/devices/workout_devices.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'devices_sheet.dart';
import 'workout_devices_state.dart';

/// In the header of a workout in progress: a small device glyph with a
/// dot that says at a glance whether the watch (or the strap) is live
/// (the glyph green too), connected but not responding, or not connected. Nothing at all when
/// no watch with the app is paired and no strap is set up. A tap opens
/// the Devices sheet.
class DevicesButton extends StatelessWidget {
  const DevicesButton({
    required this.workoutId,
    required this.startedAt,
    super.key,
  });

  final String workoutId;
  final DateTime startedAt;

  @override
  Widget build(BuildContext context) => DevicesTicker(
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final devices = workoutDevicesOf(
          ref,
          workoutId: workoutId,
          startedAt: startedAt,
        );
        final signal = deviceSignalOf(devices);
        if (signal == null) return const SizedBox.shrink();
        final hasWatch = devices.any((d) => d.kind == DeviceKind.watch);
        return _Glyph(
          signal: signal,
          icon: hasWatch ? Icons.watch_outlined : Icons.monitor_heart_outlined,
          onTap: () => showDevicesSheet(
            context,
            workoutId: workoutId,
            startedAt: startedAt,
          ),
        );
      },
    ),
  );
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.signal, required this.icon, required this.onTap});

  final DeviceSignal signal;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (label, dot) = switch (signal) {
      DeviceSignal.live => (l10n.devicesSignalLive, c.gr),
      DeviceSignal.trouble => (l10n.devicesSignalTrouble, c.am),
      DeviceSignal.off => (l10n.devicesSignalOff, c.li),
    };
    return IconButton(
      key: ValueKey('devices_${signal.name}'),
      tooltip: label,
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            icon,
            color: switch (signal) {
              DeviceSignal.live => c.gr,
              DeviceSignal.trouble => c.tx,
              DeviceSignal.off => c.mu,
            },
          ),
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: c.card, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
