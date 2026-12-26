/// An item of a planned week as a backup keeps it: as stored, so a kind
/// or detail this version does not know comes back unchanged.
class PlannedSessionBackup {
  const PlannedSessionBackup({
    required this.id,
    required this.day,
    required this.kind,
    required this.order,
    required this.document,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlannedSessionBackup.fromJson(Map<String, Object?> json) =>
      PlannedSessionBackup(
        id: json['id']! as String,
        day: json['day']! as String,
        kind: json['kind']! as String,
        order: (json['order'] as num?)?.toInt() ?? 0,
        document: switch (json['document']) {
          final Map<String, Object?> document => document,
          _ => const {},
        },
        createdAt: DateTime.parse(json['createdAt']! as String),
        updatedAt: DateTime.parse(json['updatedAt']! as String),
      );

  final String id;

  /// `2026-12-05`.
  final String day;
  final String kind;
  final int order;
  final Map<String, Object?> document;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'day': day,
    'kind': kind,
    'order': order,
    'document': document,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };
}
