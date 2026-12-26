import 'package:drift/drift.dart';

import 'tables.dart';

/// GPS routes of outdoor cardio (schema 20), one per workout and
/// exercise. Device only, like progress photos: never synced and left out
/// of backups unless the lifter asks for them; the logged sets carry the
/// summary (distance, time, climb, splits), which is synced. Goes with
/// its workout.
@DataClassName('CardioRouteRow')
class CardioRoutes extends Table {
  TextColumn get workoutId =>
      text().references(Workouts, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()();
  DateTimeColumn get recordedAt => dateTime()();

  /// The route in `RouteCodec`'s compact form.
  BlobColumn get points => blob()();

  @override
  Set<Column<Object>> get primaryKey => {workoutId, exerciseId};
}
