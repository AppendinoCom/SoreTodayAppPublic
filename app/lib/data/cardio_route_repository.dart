import 'package:drift/drift.dart';

import '../domain/cardio/gps/gps_route.dart';
import '../domain/cardio/gps/route_codec.dart';
import 'db/app_database.dart';

/// A recorded route with the workout and exercise it belongs to.
class StoredRoute {
  const StoredRoute({
    required this.workoutId,
    required this.exerciseId,
    required this.recordedAt,
    required this.route,
  });

  final String workoutId;
  final String exerciseId;
  final DateTime recordedAt;
  final GpsRoute route;
}

/// The GPS routes on this phone (never synced).
class CardioRouteRepository {
  CardioRouteRepository(this._db);

  final AppDatabase _db;

  /// Keeps [route] for the exercise, over what was kept before.
  Future<void> save(
    String workoutId,
    String exerciseId,
    GpsRoute route,
    DateTime at,
  ) => _db
      .into(_db.cardioRoutes)
      .insertOnConflictUpdate(
        CardioRoutesCompanion.insert(
          workoutId: workoutId,
          exerciseId: exerciseId,
          recordedAt: at,
          points: RouteCodec.encode(route),
        ),
      );

  /// The routes of a workout by exercise.
  Future<Map<String, GpsRoute>> ofWorkout(String workoutId) async {
    final rows = await (_db.select(
      _db.cardioRoutes,
    )..where((row) => row.workoutId.equals(workoutId))).get();
    return {for (final row in rows) row.exerciseId: ?_decode(row)};
  }

  /// How many routes there are.
  Future<int> count() async {
    final count = _db.cardioRoutes.workoutId.count();
    final row = await (_db.selectOnly(
      _db.cardioRoutes,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<List<StoredRoute>> all() async => [
    for (final row in await _db.select(_db.cardioRoutes).get())
      if (_decode(row) case final route?)
        StoredRoute(
          workoutId: row.workoutId,
          exerciseId: row.exerciseId,
          recordedAt: row.recordedAt,
          route: route,
        ),
  ];

  /// Puts back routes from a backup; one whose workout is not here is
  /// left out.
  Future<void> restore(List<StoredRoute> routes) => _db.transaction(() async {
    final ids = {
      for (final row in await _db.select(_db.workouts).get()) row.id,
    };
    for (final stored in routes) {
      if (!ids.contains(stored.workoutId)) continue;
      await save(
        stored.workoutId,
        stored.exerciseId,
        stored.route,
        stored.recordedAt,
      );
    }
  });

  /// Deletes every route for good; the workouts keep their summaries.
  Future<void> deleteAll() => _db.delete(_db.cardioRoutes).go();

  GpsRoute? _decode(CardioRouteRow row) {
    try {
      return RouteCodec.decode(row.points);
    } on FormatException {
      return null;
    }
  }
}
