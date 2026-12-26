import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/cardio/live_session.dart';
import '../../../domain/workout_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../watch/watch_live_view.dart';
import '../workout_controller.dart';
import 'heart_rate_line.dart';
import 'live_heart.dart';

/// For a cardio exercise without a session timer of its own (a treadmill
/// run added to a lifting workout): Full screen opens the live view for
/// it, as one open session in the same workout. When the session is
/// finished there, its time, the distance a device measured and the heart
/// rate over it are logged on the set that was next when it began,
/// unless the watch ran it too: the watch logs its own then.
class OpenLiveEntry extends ConsumerStatefulWidget {
  const OpenLiveEntry({
    required this.workoutId,
    required this.sheet,
    required this.onOpen,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final VoidCallback onOpen;

  @override
  ConsumerState<OpenLiveEntry> createState() => _OpenLiveEntryState();
}

class _OpenLiveEntryState extends ConsumerState<OpenLiveEntry> {
  Timer? _ticker;

  /// The set the running session goes on; `null` while none runs.
  int? _target;

  /// Whether the watch ran the session along (and so logs it).
  bool _watchJoined = false;

  String get _key => '${widget.workoutId}/${widget.sheet.key}';

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final clock = ref.read(segmentClocksProvider)[_key];
    final lines = widget.sheet.lines;
    if (clock == null || !clock.isStarted) {
      _target = null;
      _watchJoined = false;
      return;
    }
    _target ??= openSessionLine([for (final l in lines) l.isLogged]);
    final live = ref.read(watchLiveProvider).value;
    final now = ref.read(clockProvider)();
    if (!clock.isFinished) {
      if (live != null &&
          live.workoutId == widget.workoutId &&
          live.exerciseKey == widget.sheet.key &&
          live.isFreshAt(now)) {
        _watchJoined = true;
      }
      return;
    }
    final target = _target;
    if (!_watchJoined && target != null && !lines[target].isLogged) {
      final entry = openSessionEntry(
        seconds: clock.done.fold(0, (a, b) => a + b),
        meters: live != null && live.workoutId == widget.workoutId
            ? live.meters
            : null,
        tracker: ref.read(liveZoneTrackersProvider)[_key],
        strap: strapMetricsOf(ref),
      );
      unawaited(
        ref
            .read(workoutProvider(widget.workoutId).notifier)
            .logSet(widget.sheet, lines[target], entry),
      );
    }
    ref.read(segmentClocksProvider.notifier).reset(_key);
    ref.read(liveZoneTrackersProvider.notifier).reset(_key);
    _target = null;
    _watchJoined = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final running = ref.watch(segmentClocksProvider)[_key]?.isStarted ?? false;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.tonalIcon(
            key: const Key('cardio_full_screen'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            onPressed: widget.onOpen,
            icon: Icon(
              running
                  ? Icons.monitor_heart_rounded
                  : Icons.open_in_full_rounded,
              size: 20,
            ),
            label: Text(
              running ? l10n.cardioLiveOpen : l10n.cardioLiveFullScreen,
            ),
          ),
          if (!running) ...[
            const SizedBox(height: 6),
            Text(
              l10n.cardioLiveFullScreenHint,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: c.mu),
            ),
          ],
        ],
      ),
    );
  }
}
