import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/gps_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../domain/cardio/cardio_segment.dart';
import '../../domain/cardio/gps/gps_recorder.dart';
import '../../domain/cardio/segment_clock.dart';
import '../../domain/cardio/session_goal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import 'cardio_labels.dart';
import 'cardio_segment_controls.dart';
import 'goal_live.dart';
import 'segment_current.dart';
import 'gps/gps_choice.dart';
import 'gps/gps_live.dart';
import 'gps/gps_sessions.dart';
import 'segment_clocks.dart';
import 'session_controls.dart';

/// The workout and exercise an outdoor session's route belongs to.
class GpsTarget {
  const GpsTarget({required this.workoutId, required this.exerciseId});

  final String workoutId;
  final String exerciseId;
}

/// The timer of a structured session on the workout screen: the segment
/// on with its target and the time it has left (or the distance to go),
/// the one after it, start / pause and next. A timed segment ends by
/// itself; each finished segment is logged with the time it took (and its
/// planned distance), unless the lifter logged it already.
///
/// An outdoor session ([gps] set) can record with GPS: then the distance,
/// pace and climb show live, a segment by distance ends when it is
/// covered, auto-pause pauses the timer too, and each segment is logged
/// with the distance and climb GPS measured (the last with the splits).
///
/// A free session ([goal] set) has one open segment that never ends by
/// itself: the panel shows the way to its goal, signals once with
/// [onGoalReached] when it is reached, and goes on until Finish.
class CardioSegmentPanel extends ConsumerStatefulWidget {
  const CardioSegmentPanel({
    required this.clockKey,
    required this.segments,
    required this.modality,
    required this.isLogged,
    required this.onSegmentDone,
    this.isRunWalk = false,
    this.gps,
    this.goal,
    this.onGoalReached,
    this.onOpenLive,
    super.key,
  });

  final String clockKey;
  final List<CardioSegment> segments;
  final CardioModality modality;
  final bool isRunWalk;

  /// Where a GPS route goes; `null` for a session indoors.
  final GpsTarget? gps;

  /// What a free session runs towards; `null` for a planned one.
  final SessionGoal? goal;

  /// Called once when the goal is reached.
  final VoidCallback? onGoalReached;

  /// Opens the live view (heart rate and zones, large); on Start too.
  final VoidCallback? onOpenLive;

  /// Whether the set of segment `i` is logged.
  final bool Function(int index) isLogged;

  /// Segment [index] is over after [seconds], with what GPS measured of it
  /// when it recorded.
  final void Function(int index, int seconds, SegmentGps? gps) onSegmentDone;

  @override
  ConsumerState<CardioSegmentPanel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<CardioSegmentPanel> {
  Timer? _ticker;
  bool _gpsChosen = false;

  /// Whether the goal was reached at the last look; `null` before one.
  bool? _goalReached;

  /// How many finished segments were handed to [onSegmentDone] already.
  int _seenDone = 0;

  SegmentClocks get _clocks => ref.read(segmentClocksProvider.notifier);
  GpsSessions get _gps => ref.read(gpsSessionsProvider.notifier);
  DateTime get _now => ref.read(clockProvider)();
  String get _key => widget.clockKey;
  SegmentClock get _clock => _clocks.of(_key, widget.segments);

  GpsSession? get _session => widget.gps == null ? null : _gps.of(_key);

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
    final session = _session;
    if (session != null && session.isLive && _followGps(session)) return;
    final before = _clock;
    if (before.isRunning) {
      _checkGoal(before);
      _clocks.settle(_key, widget.segments);
    }
    // Segments the watch ended, or the live view, are logged here too.
    _logFinished(_seenDone, _clock);
    setState(() {});
  }

  /// Lets GPS pause and resume the timer and end a segment by distance;
  /// whether it ended one.
  bool _followGps(GpsSession session) {
    final clock = _clock;
    final status = session.recorder.status;
    if (status == GpsStatus.autoPaused && clock.isRunning) {
      _clocks.pause(_key, widget.segments);
    } else if (status == GpsStatus.recording && clock.isPaused) {
      _clocks.resume(_key, widget.segments);
    }
    final meters = clock.current?.meters;
    if (clock.isRunning &&
        clock.current?.seconds == null &&
        meters != null &&
        session.segmentMeters >= meters) {
      _skip();
      return true;
    }
    return false;
  }

  /// Measured metres of the session, `null` when nothing measures them.
  num? get _measuredMeters {
    final session = _session;
    return session != null && session.isLive ? session.segmentMeters : null;
  }

  void _checkGoal(SegmentClock clock) {
    final goal = widget.goal;
    if (goal == null || goal.isOpen) return;
    final reached = goalProgress(
      goal,
      seconds: clock.elapsed(_now),
      meters: _measuredMeters,
    ).isReached;
    if (_goalReached == false && reached) widget.onGoalReached?.call();
    _goalReached = reached;
  }

  void _logFinished(int from, SegmentClock clock) {
    final unit = ref.read(distanceUnitProvider);
    if (clock.done.length > _seenDone) _seenDone = clock.done.length;
    for (var i = from; i < clock.done.length; i++) {
      final gps = _session == null
          ? null
          : _gps.endSegment(
              _key,
              last: i == widget.segments.length - 1,
              splitMeters: unit.meters,
            );
      if (!widget.isLogged(i)) widget.onSegmentDone(i, clock.done[i], gps);
    }
  }

  void _skip() {
    _clocks.skip(_key, widget.segments);
    _logFinished(_seenDone, _clock);
  }

  void _start() {
    final gps = widget.gps;
    if (gps != null && _gpsChosen) {
      _gps.start(
        _key,
        modality: widget.modality,
        workoutId: gps.workoutId,
        exerciseId: gps.exerciseId,
        autoPause: ref.read(gpsPrefsProvider).value?.autoPause ?? true,
      );
    }
    _clocks.start(_key, widget.segments);
    widget.onOpenLive?.call();
  }

  SessionControls get _controls => SessionControls(ref, _key, widget.segments);

  void _pause() => _controls.pause();

  void _resume() => _controls.resume();

  /// Gives up GPS for the rest of the session: what it recorded is kept,
  /// the segments left are logged as the timer has them.
  Future<void> _byHand() async {
    await _gps.discard(_key);
    if (mounted) setState(() => _gpsChosen = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    ref.watch(segmentClocksProvider);
    ref.watch(gpsSessionsProvider);
    final clock = _clock;
    final now = _now;
    final current = clock.current;
    final session = _session;
    final gps = widget.gps;
    return Container(
      key: const Key('cardio_segment_panel'),
      margin: const EdgeInsets.fromLTRB(6, 10, 6, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.goal == null) ...[
            SegmentStrip(clock: clock),
            const SizedBox(height: 10),
          ],
          if (gps != null && !clock.isStarted)
            GpsChoice(
              modality: widget.modality,
              onChanged: (on) => _gpsChosen = on,
            ),
          if (session != null && clock.isStarted)
            GpsLive(
              session: session,
              modality: widget.modality,
              now: now,
              onByHand: _byHand,
            ),
          if (widget.goal case final goal?)
            ..._goalParts(l10n, goal, clock, now)
          else if (current == null)
            Text(
              l10n.cardioTimerDone,
              style: AppText.cardTitle.copyWith(color: c.gr),
            )
          else ...[
            Text(
              cardioPlaceText(l10n, widget.segments, clock.index),
              key: const Key('cardio_segment_place'),
              style: AppText.caption.copyWith(color: c.mu),
            ),
            SegmentCurrent(
              segment: current,
              clock: clock,
              now: now,
              modality: widget.modality,
              isRunWalk: widget.isRunWalk,
              toGo: session != null && session.isLive && current.meters != null
                  ? current.meters! - session.segmentMeters
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              _nextText(l10n, clock),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 10),
            SegmentButtons(
              clock: clock,
              onStart: _start,
              onPause: _pause,
              onResume: _resume,
              onNext: _skip,
            ),
            ?_liveButton(l10n, clock),
          ],
        ],
      ),
    );
  }

  List<Widget> _goalParts(
    AppLocalizations l10n,
    SessionGoal goal,
    SegmentClock clock,
    DateTime now,
  ) {
    final c = context.c;
    if (clock.isFinished) {
      return [
        Text(
          l10n.cardioGoalDone,
          style: AppText.cardTitle.copyWith(color: c.gr),
        ),
      ];
    }
    return [
      GoalLive(
        goal: goal,
        modality: widget.modality,
        seconds: clock.elapsed(now),
        meters: _measuredMeters,
      ),
      const SizedBox(height: 10),
      SegmentButtons(
        clock: clock,
        onStart: _start,
        onPause: _pause,
        onResume: _resume,
        onNext: _skip,
        isFinish: true,
      ),
      ?_liveButton(l10n, clock),
    ];
  }

  /// "Live view" while the session runs.
  Widget? _liveButton(AppLocalizations l10n, SegmentClock clock) {
    final open = widget.onOpenLive;
    if (open == null || !clock.isStarted || clock.isFinished) return null;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('cardio_live_open'),
        onPressed: open,
        icon: const Icon(Icons.monitor_heart_outlined, size: 18),
        label: Text(l10n.cardioLiveOpen),
      ),
    );
  }

  String _nextText(AppLocalizations l10n, SegmentClock clock) {
    final next = clock.next;
    if (next == null) return l10n.cardioLastSegment;
    final unit = ref.read(distanceUnitProvider);
    final label = segmentLabel(l10n, next.kind, isRunWalk: widget.isRunWalk);
    return l10n.cardioNextSegment('${segmentAmount(l10n, next, unit)} $label');
  }
}
