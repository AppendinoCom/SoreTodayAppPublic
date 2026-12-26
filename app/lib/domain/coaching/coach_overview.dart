import '../week_plan/calendar_day.dart';

/// What a coach sees of their clients (`GET /v1/coach/overview`,
/// docs/adr/0005-coach-features.md): each client's last workout, this
/// week, records and program, and what happened lately. Never health data.
class CoachOverview {
  const CoachOverview({
    required this.today,
    required this.weekStart,
    required this.clients,
    required this.feed,
  });

  static CoachOverview fromWire(Map<String, Object?> json) => CoachOverview(
    today: CalendarDay.parse(json['today']! as String),
    weekStart: CalendarDay.parse(json['week_start']! as String),
    clients: [
      for (final item in _maps(json['clients'])) ClientSummary.fromWire(item),
    ],
    feed: [for (final item in _maps(json['feed'])) FeedEvent.fromWire(item)],
  );

  final CalendarDay today;
  final CalendarDay weekStart;
  final List<ClientSummary> clients;

  /// Newest first, the last 14 days.
  final List<FeedEvent> feed;

  ClientSummary? client(String userId) {
    for (final summary in clients) {
      if (summary.client.userId == userId) return summary;
    }
    return null;
  }
}

/// A client of the coach: who and since when.
class CoachedClient {
  const CoachedClient({
    required this.userId,
    required this.memberId,
    required this.since,
    this.displayName,
    this.relationshipId,
  });

  static CoachedClient fromWire(Map<String, Object?> json) => CoachedClient(
    userId: json['user_id']! as String,
    memberId: json['member_id']! as String,
    displayName: (json['display_name'] as String?)?.trim(),
    since: DateTime.parse(json['since']! as String),
    relationshipId: json['relationship_id'] as String?,
  );

  final String userId;

  /// The coaching link, to end it.
  final String? relationshipId;
  final String memberId;
  final String? displayName;
  final DateTime since;

  /// The name, or the member id for a client without one.
  String get name {
    final named = displayName;
    return named == null || named.isEmpty ? memberId : named;
  }
}

class ClientSummary {
  const ClientSummary({
    required this.client,
    required this.week,
    this.lastWorkout,
    this.program,
  });

  static ClientSummary fromWire(Map<String, Object?> json) {
    final last = json['last_workout'];
    final program = json['program'];
    return ClientSummary(
      client: CoachedClient.fromWire(_map(json['client'])),
      week: ClientWeek.fromWire(_map(json['week'])),
      lastWorkout: last == null ? null : LastWorkout.fromWire(_map(last)),
      program: program == null ? null : ClientProgram.fromWire(_map(program)),
    );
  }

  final CoachedClient client;
  final ClientWeek week;
  final LastWorkout? lastWorkout;
  final ClientProgram? program;
}

class LastWorkout {
  const LastWorkout({
    required this.id,
    required this.title,
    required this.startedAt,
    required this.records,
    this.completedAt,
  });

  static LastWorkout fromWire(Map<String, Object?> json) => LastWorkout(
    id: json['id']! as String,
    title: json['title']! as String,
    startedAt: DateTime.parse(json['started_at']! as String),
    completedAt: _time(json['completed_at']),
    records: (json['records']! as num).toInt(),
  );

  final String id;
  final String title;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int records;
}

class ClientWeek {
  const ClientWeek({
    required this.start,
    required this.done,
    required this.planned,
    required this.records,
  });

  static ClientWeek fromWire(Map<String, Object?> json) => ClientWeek(
    start: CalendarDay.parse(json['start']! as String),
    done: (json['done']! as num).toInt(),
    planned: (json['planned']! as num).toInt(),
    records: (json['records']! as num).toInt(),
  );

  final CalendarDay start;

  /// Finished workouts started this week.
  final int done;

  /// Strength and cardio sessions planned this week.
  final int planned;
  final int records;
}

class ClientProgram {
  const ClientProgram({
    required this.id,
    required this.name,
    required this.week,
    required this.paused,
    required this.endsSoon,
    this.weeks,
    this.startsOn,
  });

  static ClientProgram fromWire(Map<String, Object?> json) => ClientProgram(
    id: json['id']! as String,
    name: json['name']! as String,
    week: (json['week']! as num).toInt(),
    weeks: (json['weeks'] as num?)?.toInt(),
    paused: json['paused'] == true,
    endsSoon: json['ends_soon'] == true,
    startsOn: CalendarDay.tryParse(json['starts_on'] as String? ?? ''),
  );

  final String id;
  final String name;

  /// The week the client is in, from 1.
  final int week;

  /// Weeks in the program; `null` for one without weeks.
  final int? weeks;
  final bool paused;

  /// The client is in the last or second-to-last week.
  final bool endsSoon;

  /// The day a run not begun yet starts; `null` once it has.
  final CalendarDay? startsOn;
}

enum FeedKind { workoutFinished, plannedMissed, daySkipped }

/// A finished workout, a planned session that passed undone, or a
/// program day the client skipped (ADR 0007).
class FeedEvent {
  const FeedEvent({
    required this.kind,
    required this.at,
    required this.client,
    this.title,
    this.records,
    this.day,
    this.programName,
    this.weekNumber,
  });

  static FeedEvent fromWire(Map<String, Object?> json) => FeedEvent(
    kind: switch (json['kind']) {
      'planned_missed' => FeedKind.plannedMissed,
      'day_skipped' => FeedKind.daySkipped,
      _ => FeedKind.workoutFinished,
    },
    at: DateTime.parse(json['at']! as String),
    client: CoachedClient.fromWire(_map(json['client'])),
    title: json['title'] as String?,
    records: (json['records'] as num?)?.toInt(),
    day: CalendarDay.tryParse(json['day'] as String? ?? ''),
    programName: json['program_name'] as String?,
    weekNumber: (json['week_number'] as num?)?.toInt(),
  );

  final FeedKind kind;
  final DateTime at;
  final CoachedClient client;
  final String? title;
  final int? records;

  /// The planned day of a missed session.
  final CalendarDay? day;

  /// The program and week of a skipped day.
  final String? programName;
  final int? weekNumber;
}

Map<String, Object?> _map(Object? value) =>
    (value! as Map).cast<String, Object?>();

Iterable<Map<String, Object?>> _maps(Object? value) =>
    (value as List? ?? const []).map(_map);

DateTime? _time(Object? value) =>
    value is String ? DateTime.parse(value) : null;
