import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/gym/gym.dart';
import 'db/app_database.dart';

/// The lifter's gyms, in the order they keep them.
class GymRepository {
  GymRepository(this._db);

  final AppDatabase _db;

  Future<List<Gym>> all() async {
    final rows = _db.select(_db.gyms)
      ..orderBy([
        (gym) => OrderingTerm.asc(gym.position),
        (gym) => OrderingTerm.asc(gym.id),
      ]);
    return [for (final row in await rows.get()) _gym(row)];
  }

  /// Saves a gym, new or edited. A new one goes to the end of the list;
  /// one that is known keeps its place.
  Future<void> save(Gym gym) => _db.transaction(() async {
    final known = await (_db.select(
      _db.gyms,
    )..where((row) => row.id.equals(gym.id))).getSingleOrNull();
    await _db
        .into(_db.gyms)
        .insertOnConflictUpdate(
          _row(gym, known?.position ?? await _nextPosition()),
        );
  });

  /// Saves gyms as a backup holds them, in the order given, after the
  /// ones that are already there. A gym that is known keeps its place.
  Future<void> restoreAll(Iterable<Gym> gyms) => _db.transaction(() async {
    for (final gym in gyms) {
      await save(gym);
    }
  });

  Future<void> delete(String id) =>
      (_db.delete(_db.gyms)..where((row) => row.id.equals(id))).go();

  /// Puts the gyms in the order of [ids]; a gym left out keeps its place
  /// behind them.
  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    final rest = [
      for (final gym in await all())
        if (!ids.contains(gym.id)) gym.id,
    ];
    for (final (position, id) in [...ids, ...rest].indexed) {
      await (_db.update(_db.gyms)..where((row) => row.id.equals(id))).write(
        GymsCompanion(position: Value(position)),
      );
    }
  });

  Future<int> _nextPosition() async {
    final last = _db.gyms.position.max();
    final row = await (_db.selectOnly(
      _db.gyms,
    )..addColumns([last])).getSingle();
    return (row.read(last) ?? -1) + 1;
  }

  GymsCompanion _row(Gym gym, int position) => GymsCompanion.insert(
    id: gym.id,
    name: gym.name,
    equipment: gym.equipmentInOrder,
    position: position,
    note: Value(gym.note),
    weights: Value(
      gym.weights.isUnsaid ? null : jsonEncode(gym.weights.toJson()),
    ),
  );
}

Gym _gym(GymRow row) => Gym(
  id: row.id,
  name: row.name,
  equipment: Gym.tidyEquipment(row.equipment),
  weights: _weights(row.weights),
  note: row.note,
);

/// Stored weights; anything unreadable is left unsaid.
GymWeights _weights(String? json) {
  if (json == null) return GymWeights.unsaid;
  try {
    final decoded = jsonDecode(json);
    return decoded is Map<String, Object?>
        ? GymWeights.fromJson(decoded)
        : GymWeights.unsaid;
  } on FormatException {
    return GymWeights.unsaid;
  }
}
