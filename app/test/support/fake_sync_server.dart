import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';

class _Stored {
  _Stored(this.updatedAt, this.data, this.seq);

  String updatedAt;

  /// `null` when deleted.
  Map<String, Object?>? data;

  /// Kept from before the deletion, so a revived row has it.
  Map<String, Object?>? lastData;

  /// A deleted workout or program whose content is gone, as `api/` erases
  /// it.
  bool erased = false;

  /// The change number and moment of its erased deletion, kept when the
  /// workout comes back.
  (int, String)? erasure;
  int seq;
}

/// The sync protocol of `api/` (`docs/SYNC_AND_API.md`) in memory, for one
/// lifter: last write wins per row, deletions as writes, a deleted parent
/// hiding its children, `has_newer_child`, `missing_parent`, sets moved
/// out of a taken place, paged pulls by a change counter, bearer tokens.
class FakeSyncServer {
  FakeSyncServer({required this.now});

  /// The server's clock; no row is written later than this.
  DateTime Function() now;

  final Map<SyncCollection, Map<String, _Stored>> _rows = {
    for (final c in SyncCollection.values) c: {},
  };
  int _seq = 0;

  /// Tokens the server takes.
  final Set<String> tokens = {'token-1'};

  /// When set, every call fails as if the network were gone.
  bool offline = false;

  /// When set, the account may not sync here: sync calls answer
  /// `403 capability_required` (ADR 0002), as `api/` does.
  bool syncWithheld = false;

  /// Collections a coach manages for the lifter: pushes of them are
  /// refused with `managed_read_only` and the server's row, or a deletion
  /// mark when it has none (as `api/` does).
  Set<SyncCollection> managed = {};

  /// Every push body, for tests that look at what went up.
  final List<Map<String, Object?>> pushes = [];
  int accountDeletions = 0;

  /// What became of the sign-in when the account was deleted.
  String authUser = 'deleted';

  /// The parts of every erase call; `null`: a server that cannot yet.
  List<List<Object?>>? erasures = [];

  /// The parts it knows; a call with another one is refused.
  Set<String> eraseParts = {'history', 'wellness', 'everything'};

  late final http.Client client = MockClient(_handle);

  /// The live data of a row, `null` when it is missing or deleted.
  Map<String, Object?>? live(SyncCollection collection, String id) =>
      _rows[collection]![id]?.data;

  bool has(SyncCollection collection, String id) =>
      _rows[collection]!.containsKey(id);

  Future<http.Response> _handle(http.Request request) async {
    if (offline) throw http.ClientException('offline');
    final token = request.headers['authorization']?.replaceFirst('Bearer ', '');
    if (!tokens.contains(token)) return http.Response('', 401);
    if (syncWithheld && request.url.path.startsWith('/v1/sync/')) {
      return http.Response(
        jsonEncode({
          'code': 'capability_required',
          'capability': 'sync',
          'status': 403,
        }),
        403,
        headers: {'content-type': 'application/problem+json'},
      );
    }
    return switch ((request.method, request.url.path)) {
      ('POST', '/v1/sync/push') => _json(_push(jsonDecode(request.body))),
      ('GET', '/v1/sync/pull') => _json(_pull(request.url.queryParameters)),
      ('POST', '/v1/sync/erase') when erasures != null => _eraseCall(
        (jsonDecode(request.body) as Map)['parts'] as List<Object?>,
      ),
      ('DELETE', '/v1/account') => _deleteAccount(),
      _ => http.Response('', 404),
    };
  }

  http.Response _json(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json'},
  );

  http.Response _eraseCall(List<Object?> parts) {
    if (!eraseParts.containsAll(parts)) return http.Response('', 400);
    erasures!.add(parts);
    final all = parts.contains('everything');
    if (all || parts.contains('history')) eraseHistory(deleteFirst: false);
    if (all) _eraseTheRest();
    return http.Response('', 204);
  }

  /// Everything deleted loses its content; what hung under a deleted
  /// program is deleted with it.
  void _eraseTheRest() {
    for (final MapEntry(key: id, value: program)
        in _rows[SyncCollection.programs]!.entries) {
      if (program.data != null) continue;
      program.erased = true;
      for (final (_, _, row) in _below(SyncCollection.programs, id).toList()) {
        if (row.data == null) continue;
        row
          ..data = null
          ..updatedAt = program.updatedAt
          ..seq = ++_seq;
      }
    }
    for (final rows in _rows.values) {
      for (final row in rows.values.where((row) => row.data == null)) {
        row.lastData = null;
      }
    }
  }

  /// What the server still holds of a deleted row.
  Object? leftOf(SyncCollection collection, String id) =>
      _rows[collection]![id]?.lastData;

  /// What `DELETE /v1/training-history` does at [now], or without
  /// [deleteFirst] `POST /v1/sync/erase`.
  void eraseHistory({bool deleteFirst = true}) {
    final sets = _rows[SyncCollection.loggedSets]!;
    final exercises = _rows[SyncCollection.workoutExercises]!;
    for (final MapEntry(key: id, value: row)
        in _rows[SyncCollection.workouts]!.entries) {
      if (row.data != null) {
        if (!deleteFirst) continue;
        row
          ..updatedAt = instantOf(now())
          ..seq = ++_seq;
      }
      for (final (_, childId, _) in _below(
        SyncCollection.workouts,
        id,
      ).toList()) {
        sets.remove(childId);
        exercises.remove(childId);
      }
      row
        ..data = null
        ..lastData = null
        ..erased = true
        ..erasure = (row.seq, row.updatedAt);
    }
  }

  http.Response _deleteAccount() {
    accountDeletions++;
    for (final rows in _rows.values) {
      rows.clear();
    }
    return _json({'deleted_rows': 1, 'auth_user': authUser});
  }

  Map<String, Object?> _push(Object? body) {
    final rows = ((body! as Map)['rows'] as Map).cast<String, Object?>();
    pushes.add(rows);
    final rejected = <Map<String, Object?>>[];
    final cameBack = {
      for (final id in _sentWhole(rows))
        id: _rows[SyncCollection.workouts]![id]?.data == null,
    };
    for (final collection in SyncCollection.values) {
      for (final item
          in (rows[collection.wireName] as List? ?? const [])
              .cast<Map<String, Object?>>()) {
        final row = SyncRow.fromWire(collection, item);
        final clamp = instantOf(now());
        final at = row.updatedAt.compareTo(clamp) > 0 ? clamp : row.updatedAt;
        if (managed.contains(collection)) {
          final current = _rows[collection]![row.id];
          rejected.add({
            'collection': collection.wireName,
            'id': row.id,
            'reason': 'managed_read_only',
            'current': current == null
                ? {'id': row.id, 'updated_at': clamp, 'deleted': true}
                : _wire(row.id, current),
          });
          continue;
        }
        final reason = row.isDeleted
            ? _delete(row, at)
            : _write(row, at, isWhole: item['whole'] == true);
        if (reason != null) {
          final current = _rows[collection]![row.id];
          rejected.add({
            'collection': collection.wireName,
            'id': row.id,
            'reason': reason,
            'current': current == null || reason == 'erased'
                ? null
                : _wire(row.id, current),
          });
        }
      }
    }
    _settlePlaces(rejected);
    _settleWhole(rows, cameBack);
    return {'applied': 0, 'unchanged': 0, 'rejected': rejected, 'cursor': _seq};
  }

  String? _delete(SyncRow row, String at) {
    final current = _rows[row.collection]![row.id];
    if (current == null) return null;
    if (current.updatedAt.compareTo(at) >= 0) {
      return current.data == null ? null : 'stale';
    }
    final newest = _newestLiveBelow(row.collection, row.id);
    if (current.data != null && newest != null && newest.compareTo(at) > 0) {
      _touchBelow(row.collection, row.id);
      return 'has_newer_child';
    }
    current
      ..lastData = current.data
      ..data = null
      ..updatedAt = at
      ..seq = ++_seq;
    return null;
  }

  String? _write(SyncRow row, String at, {required bool isWhole}) {
    final current = _rows[row.collection]![row.id];
    if (current != null && current.updatedAt.compareTo(at) >= 0) {
      final same =
          current.updatedAt == at &&
          const DeepCollectionEquality().equals(current.data, row.data);
      return same ? null : 'stale';
    }
    if (current != null && current.erased && !isWhole) return 'erased';
    final parent = row.collection.parent;
    final parentId = row.collection.parentIdOf(row.id, row.data!);
    if (parent != null && parentId != null) {
      final above = _rows[parent]![parentId];
      if (above == null) return 'missing_parent';
      if (above.erased) return 'erased';
      if (above.data == null && above.updatedAt.compareTo(at) < 0) {
        // A row written after its parent was deleted brings it back.
        above
          ..data = above.lastData
          ..updatedAt = at
          ..seq = ++_seq;
        _touchBelow(parent, parentId);
      }
    }
    _rows[row.collection]![row.id] = _Stored(at, row.data, ++_seq)
      ..erasure = current?.erasure;
    return null;
  }

  static Iterable<String> _sentWhole(Map<String, Object?> rows) => [
    for (final item
        in (rows[SyncCollection.workouts.wireName] as List? ?? const [])
            .cast<Map<String, Object?>>())
      if (item['whole'] == true) item['id']! as String,
  ];

  /// A workout sent whole takes the place of the copies held under it, and
  /// one that [cameBack] from its deletion has only what was sent. (The
  /// server also keeps a copy written later than the one sent.)
  void _settleWhole(Map<String, Object?> rows, Map<String, bool> cameBack) {
    const exercises = SyncCollection.workoutExercises;
    final sent = {
      for (final item
          in (rows[exercises.wireName] as List? ?? const [])
              .cast<Map<String, Object?>>())
        item['id'],
    };
    for (final MapEntry(key: id, value: isBack) in cameBack.entries) {
      final logged = [
        for (final (collection, childId, row) in _below(
          SyncCollection.workouts,
          id,
        ))
          if (collection == exercises && row.data != null) (childId, row),
      ];
      final own = logged.where((e) => sent.contains(e.$1)).toList();
      for (final (childId, row) in logged) {
        if (sent.contains(childId)) continue;
        final isCopied = own.any((e) => _isCopy(childId, row, e.$1, e.$2));
        if (!isBack && !isCopied) continue;
        row
          ..lastData = row.data
          ..data = null
          ..updatedAt = _rows[SyncCollection.workouts]![id]!.updatedAt
          ..seq = ++_seq;
      }
    }
  }

  bool _isCopy(String heldId, _Stored held, String sentId, _Stored sent) {
    Set<String> moments(String id) => {
      for (final (_, _, set) in _below(SyncCollection.workoutExercises, id))
        if (set.data case final data?) '${data['type']}/${data['logged_at']}',
    };
    return held.data!['exercise_id'] == sent.data!['exercise_id'] &&
        held.data!['slot_id'] == sent.data!['slot_id'] &&
        moments(sentId).containsAll(moments(heldId));
  }

  /// Two live sets in one place: the one logged later moves on.
  void _settlePlaces(List<Map<String, Object?>> rejected) {
    final sets = _rows[SyncCollection.loggedSets]!;
    final byPlace = groupBy(
      sets.entries.where((e) => e.value.data != null),
      (MapEntry<String, _Stored> e) =>
          '${e.value.data!['workout_exercise_id']}/${e.value.data!['type']}/'
          '${e.value.data!['set_index']}',
    );
    for (final taken in byPlace.values.where((list) => list.length > 1)) {
      taken.sort(
        (a, b) => (a.value.data!['logged_at'] as String).compareTo(
          b.value.data!['logged_at'] as String,
        ),
      );
      for (final moved in taken.skip(1)) {
        final data = moved.value.data!;
        final used = sets.values
            .where(
              (s) =>
                  s.data != null &&
                  s.data!['workout_exercise_id'] ==
                      data['workout_exercise_id'] &&
                  s.data!['type'] == data['type'],
            )
            .map((s) => (s.data!['set_index']! as num).toInt());
        moved.value
          ..data = {...data, 'set_index': used.max + 1}
          ..seq = ++_seq;
        rejected.removeWhere((r) => r['id'] == moved.key);
        rejected.add({
          'collection': SyncCollection.loggedSets.wireName,
          'id': moved.key,
          'reason': 'adjusted',
          'current': _wire(moved.key, moved.value),
        });
      }
    }
  }

  Iterable<(SyncCollection, String, _Stored)> _below(
    SyncCollection collection,
    String id,
  ) sync* {
    for (final child in SyncCollection.values.where(
      (c) => c.parent == collection,
    )) {
      for (final MapEntry(key: childId, value: row) in _rows[child]!.entries) {
        final data = row.data ?? row.lastData;
        if (data == null || child.parentIdOf(childId, data) != id) continue;
        yield (child, childId, row);
        yield* _below(child, childId);
      }
    }
  }

  String? _newestLiveBelow(SyncCollection collection, String id) => _below(
    collection,
    id,
  ).where((e) => e.$3.data != null).map((e) => e.$3.updatedAt).maxOrNull;

  /// Every device gets what hangs under the row again.
  void _touchBelow(SyncCollection collection, String id) {
    for (final (_, _, row) in _below(collection, id).toList()) {
      row.seq = ++_seq;
    }
  }

  bool _hidden(SyncCollection collection, String id, _Stored row) {
    final parent = collection.parent;
    final data = row.data;
    if (parent == null || data == null) return false;
    final parentId = collection.parentIdOf(id, data)!;
    final above = _rows[parent]![parentId];
    return above == null ||
        above.data == null ||
        _hidden(parent, parentId, above);
  }

  /// The erased deletions a device at [cursor] has not heard of, of
  /// workouts written again since: a page of their own, before the rest.
  Map<String, Object?>? _erasuresAfter(int cursor) {
    final news = [
      for (final MapEntry(key: id, value: row)
          in _rows[SyncCollection.workouts]!.entries)
        if (row.erasure case (final seq, final at)
            when seq > cursor && seq != row.seq)
          (id, seq, at),
    ];
    if (news.isEmpty) return null;
    return {
      'rows': {
        SyncCollection.workouts.wireName: [
          for (final (id, _, at) in news)
            {'id': id, 'updated_at': at, 'deleted': true, 'data': null},
        ],
      },
      'cursor': news.map((e) => e.$2).max,
      'has_more': true,
    };
  }

  Map<String, Object?> _pull(Map<String, String> query) {
    final cursor = int.parse(query['cursor'] ?? '0');
    if (_erasuresAfter(cursor) case final page?) return page;
    final limit = int.parse(query['limit'] ?? '500');
    final changed = [
      for (final MapEntry(key: collection, value: rows) in _rows.entries)
        for (final MapEntry(key: id, value: row) in rows.entries)
          if (row.seq > cursor) (collection, id, row),
    ]..sort((a, b) => a.$3.seq.compareTo(b.$3.seq));
    final page = changed.take(limit).toList();
    final body = <String, List<Map<String, Object?>>>{};
    for (final (collection, id, row) in page) {
      final wire = _wire(id, row);
      if (_hidden(collection, id, row)) {
        wire
          ..['deleted'] = true
          ..['data'] = null;
      }
      (body[collection.wireName] ??= []).add(wire);
    }
    final hasMore = changed.length > limit;
    return {
      'rows': body,
      'cursor': hasMore ? page.last.$3.seq : _seq,
      'has_more': hasMore,
    };
  }

  Map<String, Object?> _wire(String id, _Stored row) => {
    'id': id,
    'updated_at': row.updatedAt,
    'deleted': row.data == null,
    'data': row.data,
  };
}
