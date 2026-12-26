/// The new versions the lifter turned down, by program: "Keep my version".
/// The Workouts tab stops offering them; the program library still does,
/// and a version after that one is offered everywhere again.
class KeptVersions {
  const KeptVersions([this._versions = const {}]);

  /// Reads what [toJson] wrote; anything else is no choice at all.
  factory KeptVersions.of(Object? stored) => KeptVersions({
    if (stored is Map<String, Object?>)
      for (final MapEntry(:key, :value) in stored.entries)
        if (value is String) key: value,
  });

  /// The key it is kept under among the lifter's settings.
  static const settingKey = 'programUpdates.kept';

  final Map<String, String> _versions;

  bool has(String programId, String? version) =>
      version != null && _versions[programId] == version;

  KeptVersions keeping(String programId, String version) =>
      KeptVersions({..._versions, programId: version});

  Map<String, Object?> toJson() => _versions;
}
