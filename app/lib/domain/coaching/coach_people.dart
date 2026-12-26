import '../week_plan/calendar_day.dart';

/// Someone on either side of a coaching link, as the API names them.
class CoachingPerson {
  const CoachingPerson({
    required this.userId,
    required this.memberId,
    this.displayName,
  });

  static CoachingPerson fromWire(Map<String, Object?> json) => CoachingPerson(
    userId: json['user_id']! as String,
    memberId: json['member_id'] as String? ?? '',
    displayName: json['display_name'] as String?,
  );

  final String userId;
  final String memberId;
  final String? displayName;

  /// The name when set, otherwise the member id as people write it.
  String get name {
    final display = displayName?.trim() ?? '';
    return display.isNotEmpty ? display : formatMemberId(memberId);
  }
}

/// `ABCD-EFGH`: the member id as it is shown and read out.
String formatMemberId(String memberId) {
  final raw = memberId.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  return raw.length == 8 ? '${raw.substring(0, 4)}-${raw.substring(4)}' : raw;
}

enum RelationshipStatus { pending, active, ended, declined }

/// A coaching link: a request until the client accepts it, then active.
class CoachRelationship {
  const CoachRelationship({
    required this.id,
    required this.status,
    required this.coach,
    required this.client,
    required this.createdAt,
  });

  static CoachRelationship fromWire(Map<String, Object?> json) =>
      CoachRelationship(
        id: json['id']! as String,
        status: RelationshipStatus.values.firstWhere(
          (status) => status.name == json['status'],
          orElse: () => RelationshipStatus.ended,
        ),
        coach: CoachingPerson.fromWire(_map(json['coach'])),
        client: CoachingPerson.fromWire(_map(json['client'])),
        createdAt: DateTime.parse(json['created_at']! as String),
      );

  final String id;
  final RelationshipStatus status;
  final CoachingPerson coach;
  final CoachingPerson client;
  final DateTime createdAt;
}

/// The pending requests around [userId]: those a coach sent to them, and
/// those they sent to a lifter as a coach.
({List<CoachRelationship> incoming, List<CoachRelationship> sent})
pendingRequests(List<CoachRelationship> links, String userId) => (
  incoming: [
    for (final link in links)
      if (link.status == RelationshipStatus.pending &&
          link.client.userId == userId)
        link,
  ],
  sent: [
    for (final link in links)
      if (link.status == RelationshipStatus.pending &&
          link.coach.userId == userId)
        link,
  ],
);

enum CoachNotificationKind {
  coachRequest('coach_request'),
  clientJoined('client_joined'),
  requestDeclined('request_declined'),
  coachEnded('coach_ended'),
  clientLeft('client_left'),
  workoutFinished('workout_finished'),
  plannedMissed('planned_missed'),
  other('');

  const CoachNotificationKind(this.wire);
  final String wire;

  static CoachNotificationKind of(Object? wire) => values.firstWhere(
    (kind) => kind.wire == wire,
    orElse: () => CoachNotificationKind.other,
  );
}

/// Something that happened around coaching, for the one it was sent to.
class CoachNotification {
  const CoachNotification({
    required this.id,
    required this.kind,
    required this.who,
    required this.createdAt,
    this.readAt,
    this.relationshipId,
    this.clientId,
    this.workoutId,
    this.title,
    this.day,
    this.records = 0,
  });

  static CoachNotification fromWire(Map<String, Object?> json) {
    final payload = _map(json['payload']);
    final kind = CoachNotificationKind.of(json['kind']);
    final fromCoach =
        kind == CoachNotificationKind.coachRequest ||
        kind == CoachNotificationKind.coachEnded;
    final prefix = fromCoach ? 'coach' : 'client';
    final name = payload['${prefix}_display_name'];
    final memberId = payload['${prefix}_member_id'];
    final day = payload['day'];
    final title = payload['title'];
    return CoachNotification(
      id: json['id']! as String,
      kind: kind,
      who: name is String && name.trim().isNotEmpty
          ? name.trim()
          : memberId is String
          ? formatMemberId(memberId)
          : '',
      createdAt: DateTime.parse(json['created_at']! as String),
      readAt: json['read_at'] is String
          ? DateTime.parse(json['read_at']! as String)
          : null,
      relationshipId: payload['relationship_id'] as String?,
      clientId: payload['client_user_id'] as String?,
      workoutId: payload['workout_id'] as String?,
      title: title is String && title.trim().isNotEmpty ? title.trim() : null,
      day: day is String ? CalendarDay.tryParse(day) : null,
      records: (payload['records'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final CoachNotificationKind kind;

  /// The other person: the client, or the coach for a request or an end
  /// from a coach. Empty when the server named nobody.
  final String who;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? relationshipId;
  final String? clientId;
  final String? workoutId;
  final String? title;

  /// The day a missed session was planned for.
  final CalendarDay? day;
  final int records;

  bool get unread => readAt == null;
}

class CoachNotifications {
  const CoachNotifications({required this.items, required this.unread});

  static CoachNotifications fromWire(Map<String, Object?> json) =>
      CoachNotifications(
        items: [
          for (final item in json['notifications'] as List? ?? const [])
            CoachNotification.fromWire(_map(item)),
        ],
        unread: (json['unread_count'] as num?)?.toInt() ?? 0,
      );

  final List<CoachNotification> items;
  final int unread;
}

enum InviteStatus { pending, accepted, revoked, expired }

/// A link a coach made to invite a lifter.
class CoachInvite {
  const CoachInvite({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.email,
    this.url,
  });

  static CoachInvite fromWire(Map<String, Object?> json) => CoachInvite(
    id: json['id']! as String,
    status: InviteStatus.values.firstWhere(
      (status) => status.name == json['status'],
      orElse: () => InviteStatus.expired,
    ),
    createdAt: DateTime.parse(json['created_at']! as String),
    expiresAt: DateTime.parse(json['expires_at']! as String),
    email: json['email'] as String?,
    url: json['url'] as String?,
  );

  final String id;
  final InviteStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? email;

  /// The address to send; the server tells it only when the link is made.
  final String? url;

  /// Open at [now]: neither used, revoked nor past its end.
  bool openAt(DateTime now) =>
      status == InviteStatus.pending && expiresAt.isAfter(now);
}

Map<String, Object?> _map(Object? value) =>
    value is Map ? value.cast<String, Object?>() : const {};
