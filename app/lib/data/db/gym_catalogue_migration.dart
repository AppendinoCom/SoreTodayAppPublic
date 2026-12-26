import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/gym/coarse_equipment.dart';
import '../../domain/gym/equipment_catalogue.dart';

/// Schema 14: the equipment of every gym, stored as values of the coarse
/// vocabulary until now, becomes items of the catalogue
/// (`migrateGymEquipment`). On a device that already kept sync records
/// ([logged]) the triggers log each rewritten gym, so the account gets
/// the new lists too; on one upgraded from before sync the outbox stays
/// empty, as the first sign-in sends everything anyway.
Future<void> migrateGymsToCatalogue(
  DatabaseConnectionUser db, {
  required bool logged,
}) async {
  final rows = await db.customSelect('SELECT id, equipment FROM gyms').get();
  for (final row in rows) {
    final stored = _ids(row.read<String>('equipment'));
    final items = inCatalogueOrder(migrateGymEquipment(stored));
    await db.customUpdate(
      'UPDATE gyms SET equipment = ? WHERE id = ?',
      variables: [
        Variable.withString(jsonEncode(items)),
        Variable.withString(row.read<String>('id')),
      ],
    );
  }
  if (!logged) {
    await db.customStatement(
      "DELETE FROM sync_outbox WHERE collection = 'gyms'",
    );
  }
}

List<String> _ids(String json) {
  final decoded = jsonDecode(json);
  return decoded is List ? decoded.whereType<String>().toList() : const [];
}
