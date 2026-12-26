import 'sync_collection.dart';

/// A moment as the server writes it: UTC with six fraction digits,
/// `2026-12-05T10:00:00.123456Z`. Two moments in this shape compare as
/// text, the way the server compares them.
String instantOf(DateTime moment) {
  final utc = moment.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  final fraction = (utc.millisecond * 1000 + utc.microsecond).toString();
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-'
      '${two(utc.day)}T${two(utc.hour)}:${two(utc.minute)}:'
      '${two(utc.second)}.${fraction.padLeft(6, '0')}Z';
}

/// Any ISO 8601 moment brought to the shape of [instantOf].
String normalInstant(String text) => instantOf(DateTime.parse(text));

/// A row as it travels: its present state, or the news that it is deleted
/// (then [data] is `null`).
class SyncRow {
  const SyncRow({
    required this.collection,
    required this.id,
    required this.updatedAt,
    this.data,
    this.isWhole = false,
  });

  /// A row as the server sends it in a pull page or a rejection.
  factory SyncRow.fromWire(SyncCollection collection, Map<String, Object?> j) {
    final deleted = j['deleted'] == true;
    return SyncRow(
      collection: collection,
      id: j['id']! as String,
      updatedAt: normalInstant(j['updated_at']! as String),
      data: deleted ? null : (j['data']! as Map).cast<String, Object?>(),
    );
  }

  final SyncCollection collection;
  final String id;

  /// When it was last written, in the shape of [instantOf].
  final String updatedAt;
  final Map<String, Object?>? data;

  /// Whether everything under the row goes up with it: the server takes back
  /// a workout or a program it erased only so.
  final bool isWhole;

  bool get isDeleted => data == null;

  RowKey get key => (collection: collection, id: id);

  /// The row it hangs under; `null` at the top, and for a deleted row,
  /// which no longer says.
  RowKey? get parentKey {
    final (parent, data) = (collection.parent, this.data);
    if (parent == null || data == null) return null;
    final parentId = collection.parentIdOf(id, data);
    return parentId == null ? null : (collection: parent, id: parentId);
  }

  /// The row in the shape `POST /v1/sync/push` takes.
  Map<String, Object?> toWire() => isDeleted
      ? {'id': id, 'updated_at': updatedAt, 'deleted': true}
      : {
          'id': id,
          'updated_at': updatedAt,
          'deleted': false,
          'data': data,
          if (isWhole) 'whole': true,
        };

  @override
  String toString() =>
      '${collection.wireName}/$id@$updatedAt${isDeleted ? ' (deleted)' : ''}';
}

/// Why the server did not take a row as sent (see `docs/SYNC_AND_API.md`).
enum RejectReason {
  stale,
  missingParent,
  hasNewerChild,

  /// The lifter's coach manages the plan: a change to a program, routine,
  /// folder or planned session is not the lifter's to make.
  managedReadOnly,

  /// The row is, or hangs under, a workout or a program whose content the
  /// server erased when the lifter deleted it for good. This row was
  /// written later, so all of it goes up again as it is here.
  erased,
  adjusted;

  static RejectReason ofWire(String name) => switch (name) {
    'stale' => stale,
    'missing_parent' => missingParent,
    'has_newer_child' => hasNewerChild,
    'managed_read_only' => managedReadOnly,
    'erased' => erased,
    _ => adjusted,
  };
}

/// A row the server did not take as sent; [current] is what it holds
/// instead, which the device takes over its own.
class Rejection {
  const Rejection({
    required this.collection,
    required this.id,
    required this.reason,
    this.current,
  });

  final SyncCollection collection;
  final String id;
  final RejectReason reason;
  final SyncRow? current;

  RowKey get key => (collection: collection, id: id);
}

/// The server's answer to a push.
class PushAnswer {
  const PushAnswer({required this.rejected});

  final List<Rejection> rejected;
}

/// One page of `GET /v1/sync/pull`.
class PullPage {
  const PullPage({
    required this.rows,
    required this.cursor,
    required this.hasMore,
  });

  /// The rows, in the order of [SyncCollection]; rows of collections this
  /// app does not know are left out.
  final List<SyncRow> rows;
  final int cursor;
  final bool hasMore;
}
