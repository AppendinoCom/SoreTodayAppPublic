import '../week_plan/calendar_day.dart';
import 'gym.dart';

/// Where the lifter trains on one day only, without changing their usual
/// gym: another of their gyms, or a one-off "travelling" gym made from a
/// preset (a hotel gym, just the body, a park).
///
/// Stored with the day it is for, so it lapses on its own the next day.
class GymForToday {
  const GymForToday({required this.day, this.gymId, this.travel, this.name});

  /// Reads the stored value; anything unreadable is `null`.
  static GymForToday? fromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final day = json['day'];
    if (day is! String) return null;
    final CalendarDay parsed;
    try {
      parsed = CalendarDay.parse(day);
    } on FormatException {
      return null;
    }
    final travel = GymPreset.values
        .where((preset) => preset.name == json['travel'])
        .firstOrNull;
    final gymId = json['gym'] as String?;
    if (travel == null && gymId == null) return null;
    return GymForToday(
      day: parsed,
      gymId: travel == null ? gymId : null,
      travel: travel,
      name: json['name'] as String?,
    );
  }

  final CalendarDay day;

  /// One of the lifter's gyms; `null` for a travelling gym.
  final String? gymId;

  /// The preset of a travelling gym; `null` for one of the lifter's gyms.
  final GymPreset? travel;

  /// What a travelling gym is called, in the lifter's language.
  final String? name;

  bool isFor(CalendarDay today) => day == today;

  /// The travelling gym as a gym; `null` for one of the lifter's.
  Gym? get travelGym {
    final preset = travel;
    if (preset == null) return null;
    return Gym(
      id: travelGymId(preset),
      name: name ?? preset.name,
      equipment: preset.equipment,
    );
  }

  Map<String, Object?> toJson() => {
    'day': day.toIso(),
    'gym': ?gymId,
    'travel': ?travel?.name,
    'name': ?name,
  };
}

/// The id a travelling gym of [preset] goes by; never saved as a gym.
String travelGymId(GymPreset preset) => 'travel-${preset.name}';

/// The preset of a travelling gym from its id, or `null` for a saved gym.
GymPreset? travelPresetOf(String? gymId) => GymPreset.values
    .where((preset) => travelGymId(preset) == gymId)
    .firstOrNull;
