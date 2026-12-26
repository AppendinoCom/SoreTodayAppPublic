import 'package:collection/collection.dart';

import 'health_sync.dart';
import 'sync_collection.dart';
import 'sync_rows.dart';
import 'sync_scope.dart';

/// A row changed on this device since it last went up: inserted, updated
/// or deleted, the outbox does not say which; the row's absence does.
class OutboxEntry {
  const OutboxEntry({
    required this.collection,
    required this.id,
    required this.changedAt,
    this.parentId,
  });

  final SyncCollection collection;
  final String id;

  /// The id of the row's parent when it was last written, kept so a
  /// deletion still knows where the row hung.
  final String? parentId;

  /// When it was last changed, in the shape of [instantOf].
  final String changedAt;

  RowKey get key => (collection: collection, id: id);
}

/// What one sync sends up.
class PushPlan {
  const PushPlan({required this.batches, required this.dropped});

  /// Batches of at most the server's limit, parents first, sent in order.
  final List<List<SyncRow>> batches;

  /// Entries settled without sending: rows that stay on the device, and
  /// deletions the server makes anyway (a set of a deleted workout).
  final List<OutboxEntry> dropped;

  bool get isEmpty => batches.isEmpty;
}

/// Turns the outbox into push batches. [live] holds the present wire data
/// of every entry's row that still exists; an entry whose row is gone is a
/// deletion.
///
/// The rules:
/// 1. Each row goes up whole, as it is now, written at the moment of its
///    last change; a gone row goes up as deleted.
/// 2. Rows that stay on the device ([isSyncedRow]) are dropped, except a
///    library exercise put back as it came while the account still holds a
///    change of it ([libraryChanges]).
/// 3. A deletion under a parent that is deleted too is dropped: the server
///    hides what hangs under a deleted row and keeps it, so a set another
///    device logged into the workout meanwhile is not lost, and the
///    workout can come back whole.
/// 4. Parents before children, deletions before writes within a
///    collection (a set moved into the place of a deleted one), in batches
///    of at most [maxRows].
/// 5. Without [health], health data ([isHealthRow]) is neither sent nor
///    settled: it waits here and goes up once the lifter turns it on. A
///    deletion of it goes up all the same.
/// 6. A workout or a program of [whole] goes up in one batch with all that
///    hangs under it, after the rest, so the server never has it without.
PushPlan planPush(
  Iterable<OutboxEntry> entries,
  Map<RowKey, Map<String, Object?>> live, {
  int maxRows = 1000,
  Set<RowKey> whole = const {},
  Set<String> libraryChanges = const {},
  bool health = true,
}) {
  bool stays(OutboxEntry entry, Map<String, Object?>? data) =>
      !isSyncedRow(entry.collection, entry.id, data) &&
      !(entry.collection == SyncCollection.exercises &&
          libraryChanges.contains(entry.id));
  final all = entries.toList();
  final gone = {
    for (final entry in all)
      if (!live.containsKey(entry.key)) entry.key,
  };
  final dropped = <OutboxEntry>[];
  final rows = <SyncRow>[];
  for (final entry in all) {
    final data = live[entry.key];
    final isHealth = isHealthRow(entry.collection, entry.id);
    if (!health && isHealth && data != null) continue;
    if (stays(entry, data) || (data == null && _parentGone(entry, gone))) {
      dropped.add(entry);
      continue;
    }
    rows.add(
      SyncRow(
        collection: entry.collection,
        id: entry.id,
        updatedAt: entry.changedAt,
        data: data == null || health
            ? data
            : withoutHealthData(entry.collection, data),
        isWhole: data != null && whole.contains(entry.key),
      ),
    );
  }
  rows.sort(_pushOrder);
  final wholeOf = _wholeOf(rows, whole);
  return PushPlan(
    batches: [
      ..._chunks([
        for (final row in rows)
          if (wholeOf(row) == null) row,
      ], maxRows),
      ..._wholeBatches(rows.groupListsBy(wholeOf)..remove(null), maxRows),
    ],
    dropped: dropped,
  );
}

/// Which row of [whole] a row is or hangs under, `null` for none.
RowKey? Function(SyncRow) _wholeOf(List<SyncRow> rows, Set<RowKey> whole) {
  final byKey = {for (final row in rows) row.key: row};
  return (row) {
    RowKey? at = row.key;
    while (at != null && !whole.contains(at)) {
      at = byKey[at]?.parentKey;
    }
    return at;
  };
}

/// Packs what goes up whole into batches without cutting one in two; one
/// larger than a batch is cut, its parents first.
List<List<SyncRow>> _wholeBatches(
  Map<RowKey?, List<SyncRow>> wholes,
  int maxRows,
) {
  final batches = <List<SyncRow>>[];
  for (final rows in wholes.values) {
    final last = batches.lastOrNull;
    if (last != null && last.length + rows.length <= maxRows) {
      last.addAll(rows);
    } else {
      batches.addAll(_chunks(rows, maxRows));
    }
  }
  return batches;
}

bool _parentGone(OutboxEntry entry, Set<RowKey> gone) {
  final parent = entry.collection.parent, parentId = entry.parentId;
  if (parent == null || parentId == null) return false;
  return gone.contains((collection: parent, id: parentId));
}

int _pushOrder(SyncRow a, SyncRow b) {
  final byCollection = a.collection.index.compareTo(b.collection.index);
  if (byCollection != 0) return byCollection;
  if (a.isDeleted != b.isDeleted) return a.isDeleted ? -1 : 1;
  return a.id.compareTo(b.id);
}

List<List<SyncRow>> _chunks(List<SyncRow> rows, int size) => [
  for (var start = 0; start < rows.length; start += size)
    rows.sublist(start, (start + size).clamp(0, rows.length)),
];
