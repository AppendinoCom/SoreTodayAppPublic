import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/model/slot_change.dart';
import 'db/app_database.dart';

/// The lifter's own changes to the plan of a running program, added one at
/// a time. (Reading them back is the program repository's `activeRun`.)
class SlotChangeRepository {
  SlotChangeRepository(this._db, {String Function()? newId})
    : _newId = newId ?? const Uuid().v7;

  final AppDatabase _db;
  final String Function() _newId;

  /// Adds a change of a slot of [programId], in force from its day on.
  Future<void> add(String programId, SlotChange change) => _db
      .into(_db.slotChanges)
      .insert(
        SlotChangesCompanion.insert(
          id: _newId(),
          programId: programId,
          slotId: change.slotId,
          cycle: change.cycle,
          weekNumber: change.weekNumber,
          dayId: change.dayId,
          patch: Value(change.patch == null ? null : jsonEncode(change.patch)),
          changedAt: Value(change.changedAt?.toUtc()),
        ),
      );
}
