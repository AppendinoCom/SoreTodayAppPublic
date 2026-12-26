import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/language_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/workout_providers.dart';
import '../../../domain/rest/beep_audio.dart';
import '../../../domain/rest/rest_end_signal.dart';
import '../../../domain/rest/rest_rules.dart';
import '../../../domain/rest/rest_timer.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'rest_signals.dart';

/// A running rest and how the lifter chose to see it.
class ActiveRest {
  const ActiveRest(this.timer, {this.choice});

  final RestTimer timer;

  /// Card or circle as the lifter last tapped it; `null` follows the
  /// timer style of the settings.
  final RestDisplay? choice;
}

/// The rest timer. It lives outside the workout screen, so a rest keeps
/// running when the lifter looks at something else.
final restTimerProvider = NotifierProvider<RestTimerController, ActiveRest?>(
  RestTimerController.new,
);

/// Counts the rests written down with their sets; a workout on screen
/// watches it to show them.
final restRecordedProvider = NotifierProvider<RestRecorded, int>(
  RestRecorded.new,
);

class RestRecorded extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

class RestTimerController extends Notifier<ActiveRest?> {
  static const _tick = Duration(milliseconds: 250);

  /// A rest that ran out this long ago was announced by the notification;
  /// beeping on top of it when the app comes back would only startle.
  static const _lateness = Duration(seconds: 3);

  Timer? _ticker;
  int? _secondsLeft;

  /// The rest whose taken time is not final yet: it ends with the next set
  /// logged, even after the timer itself is gone.
  RestOrigin? _openOrigin;
  DateTime? _openSince;

  /// The workout paused, since when, and the rest it held: the rest stands
  /// still until the workout goes on.
  ({String workoutId, DateTime since, RestTimer? timer})? _paused;

  /// A rest ran out out of front and its notice was left to sound; it is
  /// taken off the lock screen when the app comes back.
  bool _noticeLeft = false;

  /// The app is kept running through this rest (`keepsAppAwake`): it
  /// beeps itself out of front, and the system notice is silent.
  bool _awake = false;

  DateTime get _now => ref.read(clockProvider)();
  AppPrefs get _prefs => ref.read(prefsProvider).value ?? const AppPrefs();
  RestSignals get _signals => ref.read(restSignalsProvider);

  @override
  ActiveRest? build() {
    final lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed();
        _followFront();
      },
      onHide: _followFront,
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _ticker?.cancel();
    });
    // Switching the timer off in the settings stops a running one.
    ref.listen(prefsProvider, (previous, next) {
      if (next.value?.timerEnabled == false) _clear();
    });
    return null;
  }

  /// Starts a rest, in place of the one running.
  void start(
    RestPlan plan, {
    String? exerciseName,
    String? workoutId,
    RestOrigin? origin,
  }) {
    final now = _now;
    unawaited(closeOpenRest(now: now));
    final timer = RestTimer.start(
      plan,
      now: now,
      exerciseName: exerciseName,
      workoutId: workoutId,
      origin: origin,
    );
    _openOrigin = origin;
    _openSince = origin == null ? null : now;
    _secondsLeft = null;
    state = ActiveRest(timer);
    _ticker ??= Timer.periodic(_tick, (_) => _check());
    _schedule(timer);
  }

  /// Makes the rest [seconds] longer, or shorter when negative.
  void shift(int seconds) {
    final rest = state;
    if (rest == null) return;
    final timer = rest.timer.shifted(seconds, now: _now);
    state = ActiveRest(timer, choice: rest.choice);
    _schedule(timer);
    _check();
  }

  /// Ends the rest early.
  void skip() {
    final rest = state;
    if (rest == null) return;
    _recordProvisional(rest.timer.elapsedSeconds(_now));
    _clear();
  }

  /// Shows the timer as a card or as the small circle from now on.
  void show(RestDisplay display) {
    final rest = state;
    if (rest != null) state = ActiveRest(rest.timer, choice: display);
  }

  /// [workoutId] was paused: its rest stops where it stands, with no
  /// signal, until [release].
  void hold(String workoutId) {
    if (_paused?.workoutId == workoutId) return;
    final timer = state?.timer;
    final held = timer?.workoutId == workoutId ? timer : null;
    _paused = (workoutId: workoutId, since: _now, timer: held);
    if (held != null) _clear();
  }

  /// [workoutId] goes on: a held rest runs on from where it stopped, and
  /// the pause does not count as rest taken.
  void release(String workoutId) {
    final paused = _paused;
    if (paused == null || paused.workoutId != workoutId) return;
    _paused = null;
    final now = _now;
    final length = now.difference(paused.since);
    if (_openOrigin?.workoutId == workoutId) {
      _openSince = _openSince?.add(length);
    }
    final timer = paused.timer?.movedBy(length);
    if (timer == null || timer.isOver(now) || state != null) return;
    _secondsLeft = null;
    state = ActiveRest(timer);
    _ticker ??= Timer.periodic(_tick, (_) => _check());
    _schedule(timer);
  }

  /// Drops the timer of [workoutId] without a word: the workout was
  /// finished or started over.
  void stopFor(String workoutId) {
    if (_openOrigin?.workoutId == workoutId) {
      _openOrigin = null;
      _openSince = null;
    }
    if (state?.timer.workoutId == workoutId) _clear();
  }

  /// A set was logged in [workoutId] (or a new rest begins): the rest
  /// before it is over, and what it really came to is written down.
  Future<void> closeOpenRest({String? workoutId, DateTime? now}) async {
    final origin = _openOrigin;
    final since = _openSince;
    if (origin == null || since == null) return;
    if (workoutId != null && origin.workoutId != workoutId) return;
    _openOrigin = null;
    _openSince = null;
    final seconds = (now ?? _now).difference(since).inSeconds;
    if (seconds < 0 || seconds > maxRestTakenSeconds) return;
    await _record(origin, seconds);
  }

  void _resumed() {
    if (_noticeLeft && state == null) {
      _noticeLeft = false;
      unawaited(_signals.cancelDone());
    }
    _check();
  }

  void _check() {
    final timer = state?.timer;
    if (timer == null) return;
    final now = _now;
    final left = timer.secondsLeft(now);
    if (left == _secondsLeft) return;
    _secondsLeft = left;
    final isLate = now.difference(timer.endsAt) > _lateness;
    if (!isLate) _sound(left);
    if (!timer.isOver(now)) return;
    if (_prefs.timerVibration && !isLate) unawaited(_signals.vibrate());
    _recordProvisional(timer.total.inSeconds);
    _clear(withdraw: withdrawsNoticeAtEnd(isInFront: _isInFront));
  }

  /// Plays the beep due with [left] seconds to go. Out of front, the end
  /// is skipped when the system's notice already sounded it.
  void _sound(int left) {
    final inFront = _isInFront;
    RestBeep? due({bool shown = false}) => inAppBeep(
      _prefs.timerBeep,
      left,
      isInFront: inFront,
      systemSoundsEnd: _signals.systemSoundsEnd,
      noticeShown: shown,
      appAwake: _awake,
    );
    final beep = due();
    if (beep == null) return;
    final audio = beepAudioFor(lowerOthers: _prefs.timerLowersAudio);
    // Kept awake, the notice is silent: the app's end is the only one.
    if (inFront || _awake || beep != RestBeep.end) {
      unawaited(_signals.beep(beep, audio));
      return;
    }
    unawaited(() async {
      final shown = await _signals.doneShown();
      if (due(shown: shown) != null) await _signals.beep(beep, audio);
    }());
  }

  /// Where the notice would sound in front too (Android), it waits only
  /// while the app is out of front: scheduled when the app leaves it,
  /// withdrawn when it comes back. The hold of a kept-awake rest is left
  /// as it is.
  void _followFront() {
    if (_signals.silentInFront) return;
    final timer = state?.timer;
    if (timer != null) _scheduleNotice(timer);
  }

  /// Until the next set is logged, the rest counts as what the timer ran.
  void _recordProvisional(int seconds) {
    final origin = _openOrigin;
    if (origin != null) unawaited(_record(origin, seconds));
  }

  Future<void> _record(RestOrigin origin, int seconds) async {
    await ref
        .read(workoutSessionRepositoryProvider)
        .setRestTaken(
          origin.workoutId,
          exerciseId: origin.exerciseId,
          slotId: origin.slotId,
          type: origin.type,
          index: origin.index,
          seconds: seconds,
        );
    if (ref.mounted) ref.read(restRecordedProvider.notifier).bump();
  }

  /// Stops the timer; [withdraw] takes back its system notice too.
  void _clear({bool withdraw = true}) {
    _ticker?.cancel();
    _ticker = null;
    _secondsLeft = null;
    if (state == null) return;
    state = null;
    if (_awake) unawaited(_signals.letSleep());
    _awake = false;
    _noticeLeft = !withdraw;
    if (withdraw) unawaited(_signals.cancelDone());
  }

  /// Whether the app is on screen. Before the first frame (tests, a cold
  /// start) it counts as in front.
  bool get _isInFront {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  /// (Re)schedules the system's notice for the end of [timer]: on every
  /// start, a longer or shorter rest and the next set's rest alike. With
  /// the timer's sound on, the app is kept running to the end as well.
  void _schedule(RestTimer timer) {
    _awake = keepsAppAwake(_prefs) && _signals.canKeepAwake;
    if (_awake) unawaited(_holdAwake(timer));
    _scheduleNotice(timer);
  }

  /// Keeps the app running for [timer]. Should that fail, the notice
  /// sounds the end again, as without it.
  Future<void> _holdAwake(RestTimer timer) async {
    final l10n = _l10n();
    final name = timer.exerciseName;
    final held = await _signals.keepAwake(
      until: timer.endsAt,
      title: l10n.restRunningTitle,
      body: name == null ? l10n.restRunningBody : l10n.restOverBodyFor(name),
    );
    if (!ref.mounted) return;
    if (state == null) {
      // The rest ended while the hold was being set up.
      unawaited(_signals.letSleep());
      return;
    }
    if (held || state?.timer != timer) return;
    _awake = false;
    _scheduleNotice(timer);
  }

  /// Schedules the notice as [restEndNotice] has it now: silent while the
  /// app is kept awake, and on Android only while out of front.
  void _scheduleNotice(RestTimer timer) {
    final l10n = _l10n();
    final name = timer.exerciseName;
    final notice = restEndNotice(
      timer,
      _prefs,
      isInFront: _isInFront,
      silentInFront: _signals.silentInFront,
      appAwake: _awake,
    );
    if (notice == null) {
      unawaited(_signals.cancelDone());
      return;
    }
    unawaited(
      _signals.scheduleDone(
        at: notice.at,
        title: l10n.restOverTitle,
        body: name == null ? l10n.restOverBody : l10n.restOverBodyFor(name),
        withSound: notice.withSound,
      ),
    );
  }

  /// The app's texts, without a widget to ask.
  AppLocalizations _l10n() => ref.read(appTextsProvider);
}
