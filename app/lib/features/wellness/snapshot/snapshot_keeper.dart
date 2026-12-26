import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../../data/account/account_providers.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/history_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../data/wellness/wellness_snapshots.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/score_snapshot.dart';
import 'snapshot_inputs_provider.dart';

/// How long the numbers wait for the next change before they are written:
/// a set logged after a set, or a sync bringing many days in, is one pass.
const _pause = Duration(seconds: 3);

/// Keeps the score snapshots the account gets (docs/WELLNESS.md 1.7) in
/// step with what the Wellness screens show, whatever changed it: a night,
/// a check-in, a workout, the plan, the goal. Called once, at the start of
/// the app.
void keepWellnessSnapshots(ProviderContainer container) {
  final keeper = SnapshotKeeper(container);
  Timer? timer;
  void soon() {
    timer?.cancel();
    timer = Timer(_pause, keeper.run);
  }

  keeper.listen(soon);
  // The first sync says what other devices wrote; none is written before.
  container.read(accountStoreProvider).changes().listen((_) => soon());
  soon();
}

/// Writes the snapshots when this device is the one to: see [run].
class SnapshotKeeper {
  SnapshotKeeper(this._container);

  final ProviderContainer _container;

  T _read<T>(ProviderListenable<T> provider) => _container.read(provider);

  /// Calls [changed] whenever something the numbers read changed. It has
  /// to be on for [run]: a stream nobody listens to is paused, and its
  /// first value would never come.
  void listen(void Function() changed) => _container
    ..listen(snapshotInputsProvider, (_, _) => changed())
    ..listen(prefsProvider, (_, _) => changed())
    ..listen(healthEnabledProvider, (_, _) => changed())
    ..listen(wellnessAccessAskedProvider, (_, _) => changed());

  /// What the last pass was worked out from, and its day.
  ({SnapshotInputs inputs, CalendarDay today})? _last;
  Future<void>? _running;
  bool _again = false;

  /// One pass over the days that can have changed since the last one; the
  /// first of a run of the app, and the first of a day, over all of them.
  /// A call while one runs has it run once more.
  Future<void> run() async {
    if (_running != null) {
      _again = true;
      return _running;
    }
    _running = _passes();
    await _running;
  }

  Future<void> _passes() async {
    try {
      do {
        _again = false;
        await _pass();
      } while (_again);
    } on Object catch (error) {
      // The kind only: the rows hold health data (ENGINEERING_STANDARDS §7).
      debugPrint('Snapshots not written: ${error.runtimeType}');
    } finally {
      _running = null;
    }
  }

  Future<void> _pass() async {
    await _loaded();
    if (!await _isWriter()) return;
    final today = CalendarDay.of(_read(clockProvider)());
    final inputs = _read(snapshotInputsProvider);
    final last = _last;
    CalendarDay? since;
    if (last != null && last.today == today) {
      since = firstChangedDay(
        last.inputs,
        inputs,
        everything: today.addDays(1 - snapshotDays),
      );
      if (since == null) return;
    }
    await WellnessSnapshots(
      _read(wellnessRepositoryProvider),
      clock: _read(clockProvider),
    ).refresh(inputs, today: today, since: since);
    _last = (inputs: inputs, today: today);
  }

  /// Waits for what the numbers read: half of it would give wrong ones.
  Future<void> _loaded() => Future.wait([
    _read(prefsProvider.future),
    _read(trainingLogProvider.future),
    _read(exerciseCatalogueProvider.future),
    _read(wellnessDaysProvider.future),
    _read(checkInsProvider.future),
    // The resting heart rate of the automatic zones; a health store that
    // fails holds no number up.
    _read(readinessInputsProvider.future).then((_) {}, onError: (_) {}),
  ]);

  /// Whether this device writes the numbers of the account: with Wellness
  /// on, once it has synced and so knows what is there, and either it reads
  /// the nights itself or nobody does. A second device without them would
  /// put its own, poorer numbers over the ones of the phone with the watch.
  Future<bool> _isWriter() async {
    if (!(await _read(prefsProvider.future)).wellnessActive) return false;
    if (await _read(accountStoreProvider).lastSyncedAt() == null) return false;
    final reads =
        await _read(healthEnabledProvider.future) &&
        await _read(wellnessAccessAskedProvider.future);
    return reads || (await _read(wellnessDaysProvider.future)).isEmpty;
  }
}
