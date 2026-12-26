import 'package:material_ui/material_ui.dart';

import '../../domain/cardio/heart_zones.dart';

/// The colour of heart-rate [zone] 1–5, shared with the watch.
Color zoneColor(int zone) {
  final hex = heartZoneColors[zone.clamp(1, 5) - 1].substring(1);
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}
