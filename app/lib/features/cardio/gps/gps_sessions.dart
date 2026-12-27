import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/gps_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/cardio/cardio_modality.dart';
import '../../../domain/cardio/gps/gps_fix.dart';
import '../../../domain/cardio/gps/gps_profile.dart';
import '../../../domain/cardio/gps/gps_recorder.dart';
import '../../../domain/cardio/gps/gps_route.dart';
import '../../../domain/cardio/gps/location_source.dart';

/// What GPS measured over one segment of a session.
class SegmentGps {
  const SegmentGps({
    required this.meters,
    required this.climb,
    this.splits,
    this.splitMeters,
  });

  final double meters;
  final double climb;

  /// The whole outing's splits, given with its last segment.
  final List<int>? splits;
  final int? splitMeters;
}

/// One exercise's GPS recording, live.
class GpsSession {
  GpsSession(
    this.recorder, {
    required this.workoutId,
    required this.exerciseId,
  });

  final GpsRecorder recorder;
  final String workoutId;
  final String exerciseId;
  StreamSubscription<GpsFix>? subscription;

  /// A problem the stream reported, for the lifter to see.
  LocationProblem? problem;

  /// Metres and climb where the current segment began.
  double markMeters = 0;
  double markClimb = 0;

  bool get isLive => subscription != null;

  /// Metres covered in the current segment.
  double get segmentMeters => recorder.meters - markMeters;
}

/// The GPS recordings of outdoor sessions on the workout screen, by the
/// segment clock's key (`workoutId/exercise key`). Kept outside the cards
/// like the clocks, so a recording runs on while its card is closed. A
/// recording whose workout is finished or gone stops by itself, so the
/// location is never read after the session.
final gpsSessionsProvider =
    NotifierProvider<GpsSessions, Map<String, GpsSession>>(GpsSessions.new);

class GpsSessions extends Notifier<Map<String, GpsSession>> {
  Timer? _ticker;
  int _ticks = 0;

  /// The sessions, readable while the notifier is disposed too.
  final _sessions = <String, GpsSession>{};

  @override
  Map<String, GpsSession> build() {
    ref.onDispose(() {
      _ticker?.cancel();
      for (final session in _sessions.values) {
        session.subscription?.cancel();
      }
    });
    return const {};
  }

  DateTime get _now => ref.read(clockProvider)();

  GpsSession? of(String key) => state[key];

  /// Starts recording [modality] for the exercise under [key].
  void start(
    String key, {
    required CardioModality modality,
    required String workoutId,
    required String exerciseId,
    required bool autoPause,
  }) {
    if (state[key]?.isLive ?? false) return;
    final session = GpsSession(
      GpsRecorder(GpsProfile.of(modality), autoPause: autoPause),
      workoutId: workoutId,
      exerciseId: exerciseId,
    )..recorder.start(_now);
    session.subscription = ref
        .read(locationSourceProvider)
        .fixes(background: true)
        .listen(
          (fix) {
            session.recorder.add(fix);
            _changed();
          },
          onError: (Object error) {
            if (error is LocationStreamError) session.problem = error.problem;
            _changed();
          },
        );
    _sessions[key] = session;
    _changed();
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause(String key) => _on(key, (s) => s.recorder.pause(_now));
  void resume(String key) => _on(key, (s) => s.recorder.resume(_now));

  /// Ends the current segment: what it covered, and the splits too when
  /// it was the [last] one, after which the recording stops and is kept.
  SegmentGps? endSegment(
    String key, {
    required bool last,
    required double splitMeters,
  }) {
    final session = state[key];
    if (session == null) return null;
    final recorder = session.recorder;
    final part = SegmentGps(
      meters: session.segmentMeters,
      climb: recorder.climb - session.markClimb,
      splits: last
          ? [
              for (final s in routeSplits(recorder.route, splitMeters))
                s.seconds,
            ]
          : null,
      splitMeters: last ? splitMeters.round() : null,
    );
    session
      ..markMeters = recorder.meters
      ..markClimb = recorder.climb;
    // The set is logged now; the route is kept in the background.
    unawaited(last ? stop(key) : _keep(session));
    _changed();
    return part;
  }

  /// Counts the current segment's metres and climb from here (it was
  /// started over); gives back what takes that back, which does nothing
  /// once another segment is on. The route itself is kept whole.
  void Function() restartSegment(String key) {
    final session = state[key];
    if (session == null) return () {};
    final (meters, climb) = (session.markMeters, session.markClimb);
    final (at, climbAt) = (session.recorder.meters, session.recorder.climb);
    session
      ..markMeters = at
      ..markClimb = climbAt;
    _changed();
    return () {
      if (session.markMeters != at || session.markClimb != climbAt) return;
      session
        ..markMeters = meters
        ..markClimb = climb;
      _changed();
    };
  }

  /// Stops reading the location for [key] and keeps the route; its moving
  /// time ends here too.
  Future<void> stop(String key) async {
    final session = state[key];
    if (session == null) return;
    session.recorder.pause(_now);
    final reading = session.subscription;
    session.subscription = null;
    _changed();
    await reading?.cancel();
    await _keep(session);
    if (_sessions.values.every((s) => !s.isLive)) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  /// Stops and forgets the recording under [key]; its route is kept.
  Future<void> discard(String key) async {
    await stop(key);
    _sessions.remove(key);
    _changed();
  }

  Future<void> _keep(GpsSession session) async {
    final route = session.recorder.route;
    if (route.points.length < 2 || !ref.mounted) return;
    await ref
        .read(cardioRouteRepositoryProvider)
        .save(session.workoutId, session.exerciseId, route, _now);
  }

  void _on(String key, void Function(GpsSession session) change) {
    final session = state[key];
    if (session == null) return;
    change(session);
    _changed();
  }

  /// Publishes the sessions; work still settling after the app closed
  /// has nobody to tell.
  void _changed() {
    if (ref.mounted) state = Map.unmodifiable(_sessions);
  }

  Future<void> _tick() async {
    final now = _now;
    for (final session in state.values) {
      if (session.isLive) session.recorder.tick(now);
    }
    _changed();
    // Every half minute: keep the route so far, and stop a recording
    // whose workout was finished or deleted elsewhere.
    if (++_ticks % 30 != 0) return;
    final workouts = ref.read(workoutRepositoryProvider);
    for (final MapEntry<String, GpsSession>(:key, value: session)
        in state.entries.toList()) {
      if (!session.isLive) continue;
      final workout = await workouts.find(session.workoutId);
      if (workout == null || workout.completedAt != null) {
        await stop(key);
      } else {
        await _keep(session);
      }
    }
  }
}
