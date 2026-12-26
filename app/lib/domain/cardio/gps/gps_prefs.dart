import '../cardio_modality.dart';

/// How this phone records outings with GPS. Device only: location access
/// is per phone, and so is the choice to keep routes in its backups.
class GpsPrefs {
  const GpsPrefs({
    this.modalities = const {},
    this.autoPause = true,
    this.routesInBackup = false,
  });

  factory GpsPrefs.fromJson(Object? json) {
    if (json is! Map) return const GpsPrefs();
    final ids = json['modalities'];
    return GpsPrefs(
      modalities: {
        if (ids is List)
          for (final id in ids)
            if (CardioModality.ofId(id as String?) case final modality?)
              if (modality.tracksGps) modality,
      },
      autoPause: json['autoPause'] != false,
      routesInBackup: json['routesInBackup'] == true,
    );
  }

  /// The settings key.
  static const key = 'gps';

  /// The outings the lifter last recorded with GPS: offered on again.
  final Set<CardioModality> modalities;

  /// Pause the clock by itself while the lifter stands still.
  final bool autoPause;

  /// Put the routes in a backup file (off: only their summaries go).
  final bool routesInBackup;

  bool tracks(CardioModality modality) => modalities.contains(modality);

  GpsPrefs copyWith({
    Set<CardioModality>? modalities,
    bool? autoPause,
    bool? routesInBackup,
  }) => GpsPrefs(
    modalities: modalities ?? this.modalities,
    autoPause: autoPause ?? this.autoPause,
    routesInBackup: routesInBackup ?? this.routesInBackup,
  );

  /// Remembers whether [modality] is recorded with GPS.
  GpsPrefs withTracking(CardioModality modality, bool on) => copyWith(
    modalities: on
        ? {...modalities, modality}
        : ({...modalities}..remove(modality)),
  );

  Map<String, Object?> toJson() => {
    'modalities': [for (final m in modalities) m.id]..sort(),
    'autoPause': autoPause,
    'routesInBackup': routesInBackup,
  };
}

extension GpsModality on CardioModality {
  /// Done outside along a way: a run, a walk, a ride or a hike.
  bool get tracksGps => isOutdoors;
}
