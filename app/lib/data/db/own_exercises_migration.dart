import 'package:drift/drift.dart';

/// Schema 38: the exercises made during a workout were kept as if a
/// program had brought them, so they could not be edited, deleted or given
/// a photo. They become the lifter's own. Where sync records are kept
/// ([logged]) the triggers log each one, so the account hears of it; on a
/// device from before sync the first sign-in sends everything anyway.
Future<void> ownWorkoutExercises(
  DatabaseConnectionUser db, {
  required bool logged,
}) async {
  await db.customStatement(
    "UPDATE exercises SET source = 'own', is_custom = 1 "
    "WHERE id LIKE 'custom-%' AND NOT is_custom",
  );
  if (!logged) {
    await db.customStatement(
      "DELETE FROM sync_outbox WHERE collection = 'exercises'",
    );
  }
}
