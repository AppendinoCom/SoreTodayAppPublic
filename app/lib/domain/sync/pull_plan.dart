import 'package:collection/collection.dart';

import 'sync_collection.dart';
import 'sync_rows.dart';
import 'sync_scope.dart';

/// What the device does with rows that came from the server.
class ApplyPlan {
  const ApplyPlan({
    required this.deletes,
    required this.writes,
    required this.settled,
  });

  static const empty = ApplyPlan(deletes: [], writes: [], settled: {});

  /// Rows to delete, children first.
  final List<SyncRow> deletes;

  /// Rows to write as the server has them, parents first.
  final List<SyncRow> writes;

  /// Outbox entries the server's row overrides; they go.
  final Set<RowKey> settled;

  bool get changesData => deletes.isNotEmpty || writes.isNotEmpty;
}

/// Decides how rows from the server meet the device's own.
///
/// [pending] is when each row with a change not yet sent was changed;
/// [local] the device's present wire data of the rows that exist here;
/// [libraryChanges] the library exercises the account holds a change of.
///
/// The rules, the server's own (last write wins per row) seen from the
/// device:
/// 1. A row changed here at the same moment or later than the server's row
///    stays as it is here; it goes up with the next push and wins there.
///    A library exercise the app itself has just brought in is no change
///    of the lifter's: it never goes up, so it must not win here either.
/// 2. Otherwise the server's row is taken, and the change waiting here is
///    settled by it.
/// 3. A row the device already has so is not written again, and a deletion
///    of a row the device does not have changes nothing.
/// 4. The device's own settings are never taken from the server, nor is a
///    plain library exercise, unless it takes back a change held here.
/// 5. Deletions children first, writes parents first; a set deleted from a
///    place is gone before another set is written there.
ApplyPlan planApply(
  Iterable<SyncRow> incoming, {
  required Map<RowKey, String> pending,
  required Map<RowKey, Map<String, Object?>> local,
  Set<String> libraryChanges = const {},
}) {
  final deletes = <SyncRow>[];
  final writes = <SyncRow>[];
  final settled = <RowKey>{};
  for (final row in incoming) {
    if (!isSyncedRow(row.collection, row.id, row.data) &&
        !_restoresLibrary(row, local[row.key])) {
      continue;
    }
    final mine = local[row.key];
    final changedHere = pending[row.key];
    if (changedHere != null) {
      final isOwnChange =
          mine == null ||
          libraryChanges.contains(row.id) ||
          isSyncedRow(row.collection, row.id, mine);
      if (isOwnChange && changedHere.compareTo(row.updatedAt) >= 0) continue;
      settled.add(row.key);
    }
    if (row.isDeleted) {
      if (mine != null) deletes.add(row);
    } else if (mine == null || !_sameData(mine, row.data!)) {
      writes.add(row);
    }
  }
  deletes.sort((a, b) => b.collection.index.compareTo(a.collection.index));
  writes.sort((a, b) => a.collection.index.compareTo(b.collection.index));
  return ApplyPlan(deletes: deletes, writes: writes, settled: settled);
}

/// Whether [row] is a library exercise put back as it came, over [mine],
/// which still carries a change (a video removed on the web).
bool _restoresLibrary(SyncRow row, Map<String, Object?>? mine) =>
    row.collection == SyncCollection.exercises &&
    row.data != null &&
    mine != null &&
    isPlainLibraryExercise(row.data!) &&
    !isPlainLibraryExercise(mine);

/// A row is the same when every field both sides know matches: a newer
/// server may add fields, an older one may lack one the device has (and
/// writing its row leaves that field alone).
bool _sameData(Map<String, Object?> mine, Map<String, Object?> theirs) =>
    mine.entries.every(
      (field) =>
          !theirs.containsKey(field.key) ||
          const DeepCollectionEquality().equals(field.value, theirs[field.key]),
    );

/// What the device does after the server's answer to a push.
class RejectionPlan {
  const RejectionPlan({
    required this.take,
    required this.keep,
    required this.parentsToSend,
    this.wholeToSend = const {},
    this.revertedByCoach = const {},
  });

  /// The server's rows the device takes over its own: rows the server held
  /// newer, a deleted workout it would not let go, a set it moved.
  final List<SyncRow> take;

  /// Sent rows that are not settled: they stay in the outbox.
  final Set<RowKey> keep;

  /// Parents the server does not have; they go up with the next push, with
  /// all that hangs under them here.
  final Set<RowKey> parentsToSend;

  /// The workouts and programs the server erased and this device changed
  /// since; each goes up again whole.
  final Set<RowKey> wholeToSend;

  /// Changes the server did not keep because the lifter's coach manages
  /// the plan; the lifter is told once.
  final Set<RowKey> revertedByCoach;
}

/// Handles the rows the server did not take as sent. [sent] holds each
/// sent row as it went up; [pendingNow] when each row of the outbox was
/// changed by now.
///
/// 1. A row the server answers with its own `current` takes it, unless the
///    lifter changed the row again while the push was on its way: that
///    newer change goes up next time.
/// 2. A row whose parent the server lacks stays in the outbox and its
///    parent goes up with it next time.
/// 3. A change refused because the coach manages the plan is never kept:
///    the server's row (or its deletion) comes back even over a newer change
///    here, which the server would refuse just the same.
/// 4. A change of a workout or a program the server erased stays in the
///    outbox and all of it goes up next time.
RejectionPlan planRejections(
  Iterable<Rejection> rejected, {
  required Map<RowKey, SyncRow> sent,
  required Map<RowKey, String> pendingNow,
}) {
  final take = <SyncRow>[];
  final keep = <RowKey>{};
  final parents = <RowKey>{};
  final whole = <RowKey>{};
  final reverted = <RowKey>{};
  for (final rejection in rejected) {
    final row = sent[rejection.key];
    final current = rejection.current;
    if (rejection.reason == RejectReason.managedReadOnly) {
      reverted.add(rejection.key);
      if (current != null) take.add(current);
      continue;
    }
    if (current == null) {
      keep.add(rejection.key);
      final parent = row?.parentKey;
      if (rejection.reason == RejectReason.erased) {
        whole.add(parent ?? rejection.key);
      } else if (parent != null) {
        parents.add(parent);
      }
      continue;
    }
    final changedSince = pendingNow[rejection.key];
    if (row != null &&
        changedSince != null &&
        changedSince.compareTo(row.updatedAt) > 0) {
      continue;
    }
    take.add(current);
  }
  take.sort((a, b) => a.collection.index.compareTo(b.collection.index));
  return RejectionPlan(
    take: take,
    keep: keep,
    parentsToSend: parents,
    wholeToSend: whole,
    revertedByCoach: reverted,
  );
}
