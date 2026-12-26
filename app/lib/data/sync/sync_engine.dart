import '../../domain/sync/pull_plan.dart';
import '../../domain/sync/push_plan.dart';
import '../../domain/sync/sync_collection.dart';
import '../../domain/sync/sync_rows.dart';
import '../../domain/sync/sync_status.dart';
import 'account_store.dart';
import 'erasure_store.dart';
import 'sync_api.dart';
import 'sync_store.dart';

/// What one sync did.
class SyncRun {
  const SyncRun({required this.changed, this.revertedByCoach = 0});

  /// The lifter's data on this device changed.
  final bool changed;

  /// Changes the server did not keep because the lifter's coach manages the
  /// plan; they are back as the server has them.
  final int revertedByCoach;
}

/// One sync of this device with the account: everything changed here goes
/// up, then everything changed elsewhere comes down, page by page. Each
/// step is saved as it completes, so a sync cut off by a lost connection
/// loses nothing and the next one carries on.
class SyncEngine {
  SyncEngine({
    required this._store,
    required this._account,
    required this._api,
    required this._erasures,
    required this._now,
    this.maxRows = 1000,
  });

  final SyncStore _store;
  final AccountStore _account;
  final SyncApi _api;
  final ErasureStore _erasures;
  final DateTime Function() _now;

  /// The most rows in one push and one pull page (the server's limit).
  final int maxRows;

  /// Syncs once. Throws [SyncFailure] when the server cannot be reached or
  /// refuses.
  Future<SyncRun> run() async {
    var changed = false;
    var reverted = 0;
    // Parents the server lacked go up in the next round, and what it erased
    // goes up whole: a set asks for its exercise, the exercise for its
    // workout.
    final whole = <RowKey, String>{};
    for (var round = 0; round < 4; round++) {
      final (taken, resend, byCoach) = await _push(whole);
      changed |= taken;
      reverted += byCoach;
      if (!resend) break;
    }
    await _erase();
    changed |= await _pull(whole);
    await _store.rememberLibraryChanges();
    await _account.markSynced(_now());
    return SyncRun(changed: changed, revertedByCoach: reverted);
  }

  /// Has the server erase what the lifter deleted here for good, now that
  /// the deletions are there. A server that cannot yet, or does not know
  /// one of the parts, is asked again with the next sync.
  Future<void> _erase() async {
    final owner = await _account.owner();
    final parts = await _erasures.owed(owner);
    if (parts.isEmpty) return;
    try {
      await _api.erase(parts);
    } on SyncFailure catch (failure) {
      if (failure.problem == SyncProblem.server &&
          const {400, 404}.contains(failure.detail)) {
        return;
      }
      rethrow;
    }
    await _erasures.done();
  }

  /// [whole] holds the workouts and programs to send with all they have,
  /// and when each was last written as it went up; one the server asks for
  /// is added, and so is a workout that goes up with all it has anyway.
  Future<(bool, bool, int)> _push(Map<RowKey, String> whole) async {
    final entries = await _store.outbox();
    if (entries.isEmpty) return (false, false, 0);
    final plan = planPush(
      entries,
      await _store.live([for (final entry in entries) entry.key]),
      maxRows: maxRows,
      whole: {...whole.keys, ...await _store.wholeWorkouts()},
      libraryChanges: await _store.libraryChanges(),
      health: await _account.sendsHealth() ?? false,
    );
    await _store.settle([
      for (final entry in plan.dropped)
        (key: entry.key, changedAt: entry.changedAt),
    ]);
    var changed = false;
    var resend = false;
    var reverted = 0;
    for (final batch in plan.batches) {
      final answer = await _api.push(batch);
      final sent = {for (final row in batch) row.key: row};
      whole.addAll({
        for (final row in batch)
          if (row.isWhole) row.key: row.updatedAt,
      });
      final rejections = planRejections(
        answer.rejected,
        sent: sent,
        pendingNow: await _store.pending(),
      );
      changed |= await _store.take(rejections.take);
      reverted += rejections.revertedByCoach.length;
      await _store.settle([
        for (final row in batch)
          if (!rejections.keep.contains(row.key))
            (key: row.key, changedAt: row.updatedAt),
      ]);
      final toSend = {...rejections.parentsToSend, ...rejections.wholeToSend};
      if (toSend.isNotEmpty) {
        whole.addAll({for (final key in rejections.wholeToSend) key: ''});
        await _store.resend(toSend);
        resend = true;
      }
    }
    return (changed, resend, reverted);
  }

  Future<bool> _pull(Map<RowKey, String> sentWhole) async {
    var changed = false;
    var cursor = await _account.cursor();
    while (true) {
      final page = await _api.pull(cursor, limit: maxRows);
      changed |= await _store.applyPage([
        for (final row in page.rows)
          if (!_isOlderErasure(row, sentWhole)) row,
      ], cursor: page.cursor);
      cursor = page.cursor;
      if (!page.hasMore) return changed;
    }
  }
}

/// Whether [row] is the deletion this device has just overruled by sending
/// all of it: taking it would clear the workout off the screen until the
/// next page brings it back.
bool _isOlderErasure(SyncRow row, Map<RowKey, String> sentWhole) {
  final sentAt = sentWhole[row.key];
  return row.isDeleted && sentAt != null && row.updatedAt.compareTo(sentAt) < 0;
}
