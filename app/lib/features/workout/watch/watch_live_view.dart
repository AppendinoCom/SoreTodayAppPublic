import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/zone_colors.dart';
import '../../settings/heart_zones_provider.dart';
import '../cardio/cardio_live_page.dart';
import 'watch_state_provider.dart';

/// The watch's latest live reading during a cardio session (P1).
final watchLiveProvider = StreamProvider.autoDispose<WatchLive>(
  (ref) => ref.watch(watchChannelProvider).live,
);

/// On the workout screen while the watch runs a cardio session of
/// [workoutId]: zone, heart rate and the segment; a tap opens the live
/// view (`CardioLivePage`).
class WatchLiveCard extends ConsumerStatefulWidget {
  const WatchLiveCard({required this.workoutId, super.key});

  final String workoutId;

  @override
  ConsumerState<WatchLiveCard> createState() => _WatchLiveCardState();
}

class _WatchLiveCardState extends ConsumerState<WatchLiveCard> {
  Timer? _recheck;

  @override
  void initState() {
    super.initState();
    // A watch that stops sending lets the card go within seconds.
    _recheck = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _recheck?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(watchLiveProvider).value;
    final now = ref.read(clockProvider)();
    if (live == null ||
        live.workoutId != widget.workoutId ||
        !live.isFreshAt(now)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: const Key('watch_live_card'),
        borderRadius: BorderRadius.circular(16),
        onTap: live.exerciseKey == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CardioLivePage(
                    workoutId: widget.workoutId,
                    sheetKey: live.exerciseKey!,
                  ),
                ),
              ),
        child: _LivePanel(live: live, large: false),
      ),
    );
  }
}

class _LivePanel extends ConsumerWidget {
  const _LivePanel({required this.live, required this.large});

  final WatchLive live;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final zones = ref.watch(heartZonesProvider);
    final zone = live.zone;
    final color = zone == null ? c.ac : zoneColor(zone);
    final big = large ? 64.0 : 32.0;
    return Container(
      padding: EdgeInsets.all(large ? 20 : 14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (live.source != null)
                Text('♥ ${live.source}', style: AppText.secondary),
              const Spacer(),
              Text(_clock(live.elapsed ?? 0), style: AppText.secondary),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (zone != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    l10n.watchLiveZone(zone),
                    style: TextStyle(
                      fontSize: big * 0.6,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                live.heartRate?.toString() ?? '--',
                style: TextStyle(
                  fontSize: big,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          if (zones != null) ...[
            const SizedBox(height: 10),
            _ZoneBar(zone: zone, target: live.targetZone),
          ],
          const SizedBox(height: 10),
          Text(_segmentLine(l10n), style: AppText.bodyLg.copyWith(color: c.tx)),
          if (live.meters != null)
            Text(
              [
                '${NumberFormat('0.00', l10n.localeName).format(live.meters! / 1000)} '
                    '${l10n.unitKm}',
                if (live.pace != null) _pace(l10n, live.pace!),
                if (live.isEstimate) l10n.watchLiveEstimate,
              ].join(' · '),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
        ],
      ),
    );
  }

  String _segmentLine(AppLocalizations l10n) {
    final left = live.secondsLeft != null
        ? l10n.watchLiveLeft(_clock(live.secondsLeft!))
        : live.metersLeft != null
        ? l10n.watchLiveLeft(l10n.unitMeters('${live.metersLeft!.round()}'))
        : '';
    return [
      ?live.title,
      if (left.isNotEmpty) left,
      if (live.segment != null && live.segments != null)
        l10n.watchLiveOf(live.segment!, live.segments!),
      if (live.isPaused) l10n.watchLivePaused,
    ].join(' · ');
  }
}

class _ZoneBar extends StatelessWidget {
  const _ZoneBar({required this.zone, required this.target});

  final int? zone;
  final int? target;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var z = 1; z <= 5; z++)
        Expanded(
          child: Container(
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: zoneColor(z).withValues(alpha: z == zone ? 1 : 0.3),
              borderRadius: BorderRadius.circular(3),
              border: z == target
                  ? Border.all(color: context.c.tx, width: 1.5)
                  : null,
            ),
          ),
        ),
    ],
  );
}

String _clock(int seconds) {
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

String _pace(AppLocalizations l10n, double secondsPerKm) =>
    l10n.cardioPace(_clock(secondsPerKm.round()), l10n.unitKm);
