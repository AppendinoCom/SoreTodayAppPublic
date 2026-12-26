import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/health/health_log.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/cardio/live_session.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../domain/watch/watch_app_opener.dart';
import '../../../domain/watch/watch_commands.dart';
import '../../../domain/watch/watch_event.dart';
import '../../../domain/watch/watch_rest.dart';
import '../../../domain/watch/watch_revision.dart';
import '../../../domain/watch/watch_set_entry.dart';
import '../../../domain/workout_sheet.dart';
import '../../cardio/cardio.dart';
import '../../../domain/watch/watch_view.dart';
import '../../program/run_state.dart';
import '../rest/rest_timer_controller.dart';
import '../workout_controller.dart';
import 'watch_offline.dart';
import 'watch_state_provider.dart';

/// A set that reaches the phone later than this after it was done (it
/// waited in the queue) is logged without starting a rest on the phone.
const _lateSet = Duration(minutes: 2);

/// Keeps the Apple Watch in step with the phone: sends what it shows
/// whenever that changes and applies the events it sends, through the
/// same controller the workout screen uses, so sync, tips and progression
/// work as for a set ticked on the phone.
///
/// Events that waited while the app was not running are applied first;
/// the returned future completes once they are (or after a few seconds).
/// They are taken again each time the app comes back to the foreground:
/// the native side may have queued some while the engine could not be
/// told (docs/watch/protocol.md, "Events").
Future<void> keepWatchCurrent(ProviderContainer container) async {
  final link = _WatchLink(container);
  container
    ..listen(watchStateProvider, (_, next) => link.send(next))
    ..read(watchChannelProvider).eventsArrived.listen((_) => link.drain())
    ..read(_drainOnResumeProvider(link.drain));
  try {
    await link.drain().timeout(const Duration(seconds: 5));
  } on TimeoutException {
    // The rest is applied in the background; the app must start anyway.
  }
}

/// Takes the waiting events when the app is back in the foreground, for
/// as long as the container lives.
final _drainOnResumeProvider = Provider.family<void, Future<void> Function()>((
  ref,
  drain,
) {
  final listener = AppLifecycleListener(onResume: () => unawaited(drain()));
  ref.onDispose(listener.dispose);
});

class _WatchLink {
  _WatchLink(this._container);

  final ProviderContainer _container;
  Future<void> _queue = Future.value();
  String? _lastSent;
  final _revisions = WatchRevisions();
  final _opener = WatchAppOpener();
  bool _hadWorkout = false;
  final _startedOnWatch = <String>{};

  /// Events of a workout the watch started alone, held while the lifter
  /// is asked what to do with it (W15).
  final _held = <String, List<WatchEvent>>{};

  DateTime get _now => _container.read(clockProvider)();

  /// Sends [state] (`null` while it loads) when it says something new.
  /// It is always the whole picture: with no workout open it says so
  /// (`workout: null`), and the watch then ends its own.
  void send(WatchState? state) {
    if (state == null) return;
    final workout = state.workout;
    _openOnWatch(workout);
    _moveTodayOn(workout);
    final content = state.contentKey;
    if (content == _lastSent) return;
    _lastSent = content;
    final numbered = state.withRevision(_revisions.next(DateTime.now()));
    unawaited(_container.read(watchChannelProvider).sendState(numbered));
  }

  /// A workout started on the phone opens on the watch at once, on its
  /// first set; an old one first seen after the app restarted waits for
  /// its first set (`WatchAppOpener`).
  void _openOnWatch(WatchWorkout? workout) {
    final opens = _opener.opensFor(
      workout,
      now: _now,
      startedOnWatch: _startedOnWatch.contains(workout?.id),
    );
    if (opens) unawaited(_container.read(watchChannelProvider).startWatchApp());
  }

  /// Once the open workout is done, today's card moves on to the next
  /// program day: the run state is read again.
  void _moveTodayOn(WatchWorkout? workout) {
    final hadOne = _hadWorkout;
    _hadWorkout = workout != null && !workout.isFinished;
    if (!hadOne || _hadWorkout) return;
    // Not while this state is being built: a provider must not be
    // rebuilt twice in one frame.
    unawaited(Future(() => _container.invalidate(runStateProvider)));
  }

  /// Takes the waiting events and applies them one after another.
  Future<void> drain() => _queue = _queue.then((_) async {
    final events = await _container.read(watchChannelProvider).takeEvents();
    for (final event in events) {
      try {
        await _apply(event);
      } on Object {
        // One event that cannot be applied must not hold up the others.
      }
    }
  });

  Future<void> _apply(WatchEvent event) async {
    if (event is WorkoutStarted) return _startedAlone(event);
    final raw = _workoutIdOf(event);
    final held = raw == null ? null : _held[raw];
    if (held != null) {
      held.add(event);
      return;
    }
    final aliases = _container.read(watchAliasesProvider);
    final workoutId =
        (raw == null ? null : aliases[raw] ?? raw) ?? await _openWorkoutId();
    if (workoutId == null) {
      final command = commandOf(event, workoutId: null, sheets: const []);
      if (command is StartTodayCommand) await _startToday();
      return;
    }
    final keepAlive = _container.listen(workoutProvider(workoutId), (_, _) {});
    try {
      final view = await _container.read(workoutProvider(workoutId).future);
      final command = commandOf(
        event,
        workoutId: view.workout.id,
        sheets: view.sheets,
        finishedAt: view.workout.completedAt,
        aliases: _container
            .read(watchAliasesProvider.notifier)
            .of(workoutId)
            .toSet(),
      );
      if (command != null) {
        await _run(
          command,
          workoutId,
          event.at,
          tracksEffort: view.tracksEffort,
        );
      }
    } finally {
      keepAlive.close();
    }
  }

  Future<void> _run(
    WatchCommand command,
    String workoutId,
    DateTime at, {
    required bool tracksEffort,
  }) async {
    final controller = _container.read(workoutProvider(workoutId).notifier);
    switch (command) {
      case LogSetCommand(:final sheet, :final line, :final values):
        await controller.logSet(
          sheet,
          line,
          watchEntryOf(values, logged: line.logged, tracksEffort: tracksEffort),
          at: at,
          startsRest: _now.difference(at) < _lateSet,
        );
      case OpenExerciseCommand(:final sheet):
        controller.open(sheet.key);
      case ChooseStartCommand(:final sheet, :final source):
        controller.chooseStart(sheet.key, source);
      case SkipExerciseCommand(:final sheet):
        await controller.setSkipped(sheet, isSkipped: true);
      case CardioClockCommand(
        :final sheet,
        :final action,
        :final at,
        :final segment,
      ):
        _container
            .read(segmentClocksProvider.notifier)
            .apply(
              '$workoutId/${sheet.key}',
              _segmentsOf(sheet),
              action,
              at,
              segment: segment,
            );
      case CompleteExerciseCommand(:final sheet, :final at):
        await controller.completeExercise(sheet, at: at, logsEntered: false);
      case AddSetCommand(:final sheet, :final type):
        await controller.addSet(sheet, type);
      case SwapExerciseCommand(:final sheet, :final exerciseId):
        await controller.swapExercise(sheet, exerciseId, fromNowOn: false);
      case FinishWorkoutCommand(:final at, :final healthSaved):
        if (healthSaved) await _claimHealth(workoutId);
        await controller.finish(at: at);
      case ClaimHealthCommand(:final workoutId):
        await _claimHealth(
          _container.read(watchAliasesProvider)[workoutId] ?? workoutId,
        );
      case StartTodayCommand():
        await _startToday();
      case DiscardWorkoutCommand():
        await controller.discard();
      case ChangeRestCommand(:final at, :final endsAt):
        _changeRest(workoutId, at, endsAt);
    }
  }

  /// Skip or the Crown on the watch's rest: the phone's rest follows.
  void _changeRest(String workoutId, DateTime at, DateTime? endsAt) {
    final rest = _container.read(restTimerProvider.notifier);
    final change = watchRestChangeOf(
      running: _container.read(restTimerProvider)?.timer,
      workoutId: workoutId,
      at: at,
      endsAt: endsAt,
      now: _now,
    );
    switch (change) {
      case SkipRest():
        rest.skip();
      case ShiftRest(:final seconds):
        rest.shift(seconds);
      case null:
        break;
    }
  }

  /// The watch saves this workout to Health; the phone's own Health write
  /// leaves it out, so Health never has it twice.
  Future<void> _claimHealth(String workoutId) => _container
      .read(healthLogProvider)
      .mark(HealthRecordKind.workoutWritten, workoutId, _now);

  Future<void> _startToday() async {
    final state = await _container.read(runStateProvider.future);
    final next = state?.progress.next;
    if (state == null || next == null) return;
    final runs = _container.read(runControllerProvider);
    if (state.run.isPaused) await runs.resume(state);
    final id = await runs.openWorkout(state, next.weekNumber, next.dayId);
    _startedOnWatch.add(id);
  }

  /// The watch started [event]'s workout with no phone in reach: make it
  /// from the day it was started from, or ask when another is open.
  Future<void> _startedAlone(WorkoutStarted event) async {
    final id = event.workoutId;
    final known =
        _held.containsKey(id) ||
        _container.read(watchAliasesProvider).containsKey(id) ||
        await _container.read(workoutRepositoryProvider).find(id) != null;
    final open = await _openWorkoutId();
    switch (watchStartOf(known: known, openWorkoutId: open)) {
      case WatchStart.none:
        return;
      case WatchStart.create:
        await _create(event);
      case WatchStart.ask:
        _held[id] = [];
        _container
            .read(watchConflictsProvider.notifier)
            .add(
              WatchConflict(
                watchWorkoutId: id,
                name: await _dayName(event) ?? '',
                startedAt: event.at,
                resolve: ({required merge}) => _settle(event, open!, merge),
              ),
            );
    }
  }

  /// Keeps both workouts, or merges the watch's into [phoneId]; then the
  /// held events are applied.
  Future<void> _settle(WorkoutStarted event, String phoneId, bool merge) =>
      _queue = _queue.then((_) async {
        final id = event.workoutId;
        if (merge) {
          _container.read(watchAliasesProvider.notifier).add(id, phoneId);
        } else {
          await _create(event);
        }
        final held = _held.remove(id) ?? const [];
        for (final e in held) {
          try {
            await _apply(e);
          } on Object {
            // As in drain: one event must not hold up the others.
          }
        }
      });

  Future<void> _create(WorkoutStarted event) async {
    final state = await _container.read(runStateProvider.future);
    final next = state?.progress.next;
    final position =
        event.day ??
        (state == null || next == null
            ? null
            : state.run.position(next.weekNumber, next.dayId));
    await _container
        .read(workoutRepositoryProvider)
        .start(id: event.workoutId, position: position, at: event.at);
    _startedOnWatch.add(event.workoutId);
    _container.invalidate(runStateProvider);
  }

  Future<String?> _dayName(WorkoutStarted event) async {
    final day = event.day;
    final state = await _container.read(runStateProvider.future);
    if (day == null || state == null) return null;
    return state.progress.plan(day.weekNumber, day.dayId).name;
  }

  Future<String?> _openWorkoutId() => _container
      .read(workoutRepositoryProvider)
      .latestOpenWorkoutId(since: _now.subtract(watchOpenWindow));
}

String? _workoutIdOf(WatchEvent event) => switch (event) {
  SessionStarted(:final workoutId) ||
  SetLogged(:final workoutId) ||
  SetEdited(:final workoutId) ||
  SetSkipped(:final workoutId) ||
  ExerciseSkipped(:final workoutId) ||
  ExerciseOpened(:final workoutId) ||
  StartChosen(:final workoutId) ||
  ExerciseCompleted(:final workoutId) ||
  SetAdded(:final workoutId) ||
  ExerciseSwapped(:final workoutId) ||
  WorkoutFinished(:final workoutId) ||
  WorkoutDiscarded(:final workoutId) ||
  WorkoutStarted(:final workoutId) ||
  CardioControl(:final workoutId) ||
  RestChanged(:final workoutId) => workoutId,
  StartRequested() => null,
};

/// The segments the session timer of [sheet] runs; one open segment
/// when the plan has none (a plain cardio exercise started on the watch
/// or full screen on the phone).
List<CardioSegment> _segmentsOf(ExerciseSheet sheet) => liveSegmentsOf([
  for (final line in sheet.lines)
    if (!line.isExtra) line.planned,
]);
