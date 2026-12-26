import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/heart_rate/heart_rate_choice.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../heart_rate/strap_provider.dart';
import 'workout_devices_state.dart';

/// The settings to store when the lifter picks [primary] in the Devices
/// sheet: that device first, the other standing in (Automatic).
Map<String, Object?> primaryChoice(HeartRatePrimary primary) => {
  AppPrefs.keyHeartRateSource: HeartRateSource.automatic.name,
  AppPrefs.keyHeartRatePrimary: primary.name,
};

/// In the Devices sheet with both the watch and a strap taking part:
/// which one the heart rate comes from first (remembered), and which one
/// it comes from now, saying so when the other stands in.
class HeartSourcePicker extends ConsumerWidget {
  const HeartSourcePicker({
    required this.workoutId,
    required this.strapName,
    super.key,
  });

  final String workoutId;
  final String strapName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final use = heartSourceUse(
      prefs.heartRateSource,
      primary: prefs.heartRatePrimary,
      now: ref.read(clockProvider)(),
      strap: ref.watch(strapProvider).reading,
      watch: watchHeartOf(ref, workoutId),
    );
    String name(HeartDevice device) =>
        device == HeartDevice.watch ? l10n.devicesWatch : strapName;
    final device = use.device;
    final (status, color) = switch (device) {
      null => (l10n.devicesHeartNone, c.mu),
      _ when use.isFallback => (
        l10n.devicesHeartFallback(
          name(
            device == HeartDevice.watch ? HeartDevice.strap : HeartDevice.watch,
          ),
          name(device),
        ),
        c.am,
      ),
      _ => (l10n.devicesHeartUsing(name(device)), c.gr),
    };
    return Padding(
      key: const Key('heart_source_picker'),
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.devicesHeartFrom,
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
          SegmentedButton<HeartRatePrimary>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: HeartRatePrimary.watch,
                icon: const Icon(Icons.watch_outlined),
                label: Text(l10n.devicesWatch, maxLines: 1),
              ),
              ButtonSegment(
                value: HeartRatePrimary.strap,
                icon: const Icon(Icons.monitor_heart_outlined),
                label: Text(
                  strapName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            selected: {shownPrimary(prefs)},
            onSelectionChanged: (picked) => ref
                .read(prefsProvider.notifier)
                .setAll(primaryChoice(picked.first)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status,
                  key: const Key('heart_source_status'),
                  style: AppText.bodySm.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
