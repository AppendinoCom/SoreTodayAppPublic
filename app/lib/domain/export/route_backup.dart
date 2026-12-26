import 'dart:convert';

import '../cardio/gps/gps_route.dart';
import '../cardio/gps/route_codec.dart';

/// A GPS route in a backup, which has it only when the lifter asked for
/// routes in backups. The points are `RouteCodec` bytes in base64.
class RouteBackup {
  const RouteBackup({
    required this.workoutId,
    required this.exerciseId,
    required this.recordedAt,
    required this.route,
  });

  factory RouteBackup.fromJson(Map<String, Object?> json) => RouteBackup(
    workoutId: json['workout']! as String,
    exerciseId: json['exercise']! as String,
    recordedAt: DateTime.parse(json['recordedAt']! as String),
    route: RouteCodec.decode(base64Decode(json['points']! as String)),
  );

  final String workoutId;
  final String exerciseId;
  final DateTime recordedAt;
  final GpsRoute route;

  Map<String, Object?> toJson() => {
    'workout': workoutId,
    'exercise': exerciseId,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
    'points': base64Encode(RouteCodec.encode(route)),
  };
}
