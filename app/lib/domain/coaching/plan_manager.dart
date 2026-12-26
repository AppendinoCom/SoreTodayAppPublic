/// The coach who manages the lifter's plan (docs/adr/0001-coaching-links.md):
/// while one does, programs, routines, routine folders and planned sessions
/// are theirs to change; the lifter still logs workouts and moves through
/// the program.
class PlanManager {
  const PlanManager({
    required this.memberId,
    this.displayName,
    this.since,
    this.relationshipId,
  });

  /// The coach as `GET /v1/coach/profile` names the lifter's active one in
  /// `coach`; `null` when [json] names none.
  static PlanManager? fromProfileWire(Map<String, Object?> json) {
    final coach = json['coach'];
    if (coach is! Map) return null;
    return fromJson(coach.cast<String, Object?>());
  }

  /// The coach as [toJson] keeps it on the device; `null` for anything else.
  static PlanManager? fromJson(Object? json) {
    if (json is! Map) return null;
    final memberId = json['member_id'];
    if (memberId is! String || memberId.isEmpty) return null;
    final name = json['display_name'];
    final since = json['since'];
    final link = json['relationship_id'];
    return PlanManager(
      relationshipId: link is String && link.isNotEmpty ? link : null,
      memberId: memberId,
      displayName: name is String && name.trim().isNotEmpty
          ? name.trim()
          : null,
      since: since is String ? DateTime.tryParse(since) : null,
    );
  }

  /// The coach's short public id, shown when they gave no name.
  final String memberId;
  final String? displayName;

  /// When the lifter accepted the coach.
  final DateTime? since;

  /// The coaching link, to end it; `null` as kept by an older build.
  final String? relationshipId;

  /// How the app names the coach: their name, or else their member id.
  String get name => displayName ?? memberId;

  Map<String, Object?> toJson() => {
    'member_id': memberId,
    if (displayName != null) 'display_name': displayName,
    if (since != null) 'since': since!.toUtc().toIso8601String(),
    if (relationshipId != null) 'relationship_id': relationshipId,
  };

  @override
  bool operator ==(Object other) =>
      other is PlanManager &&
      other.memberId == memberId &&
      other.displayName == displayName &&
      other.since == since &&
      other.relationshipId == relationshipId;

  @override
  int get hashCode => Object.hash(memberId, displayName, since, relationshipId);
}
