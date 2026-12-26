import 'dart:async';

import 'package:soretoday/data/coaching/coach_clients_api.dart';
import 'package:soretoday/domain/coaching/client_calendar.dart';
import 'package:soretoday/domain/coaching/coach_overview.dart';
import 'package:soretoday/domain/sync/sync_status.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/data/sync/account_http.dart';

/// Answers of the coach endpoints as the API sends them, around Saturday
/// 2026-12-05 (`testNow`): Sam follows a program and missed Wednesday,
/// Riley has no program.
Map<String, Object?> client(String id, String name) => {
  'user_id': id,
  'member_id': 'M-$id',
  'display_name': name,
  'relationship_id': 'rel-$id',
  'since': '2026-11-20T10:00:00.000Z',
};

const samId = '00000000-0000-4000-8000-000000000001';
const rileyId = '00000000-0000-4000-8000-000000000002';

Map<String, Object?> overviewJson() => {
  'today': '2026-12-05',
  'week_start': '2026-11-30',
  'clients': [
    {
      'client': client(samId, 'Sam Client'),
      'last_workout': {
        'id': 'w-1',
        'title': 'Squat & Press',
        'started_at': '2026-12-04T07:00:00.000Z',
        'completed_at': '2026-12-04T07:50:00.000Z',
        'records': 2,
      },
      'week': {'start': '2026-11-30', 'done': 1, 'planned': 3, 'records': 2},
      'program': {
        'id': 'coach.strength-block',
        'name': 'Strength Block',
        'cycle': 1,
        'week': 3,
        'weeks': 4,
        'paused': false,
        'ends_soon': true,
      },
    },
    {
      'client': client(rileyId, 'Riley Client'),
      'last_workout': null,
      'week': {'start': '2026-11-30', 'done': 0, 'planned': 0, 'records': 0},
      'program': null,
    },
  ],
  'feed': [
    {
      'kind': 'workout_finished',
      'at': '2026-12-04T07:50:00.000Z',
      'client': client(samId, 'Sam Client'),
      'title': 'Squat & Press',
      'workout_id': 'w-1',
      'records': 2,
      'planned_id': null,
      'day': null,
    },
    {
      'kind': 'planned_missed',
      'at': '2026-12-02T23:59:59.000Z',
      'client': client(samId, 'Sam Client'),
      'title': 'Hinge & Pull',
      'workout_id': null,
      'records': null,
      'planned_id': 'p-wed',
      'day': '2026-12-02',
    },
  ],
};

Map<String, Object?> _planned(String id, String day, String title) => {
  'id': id,
  'day': day,
  'kind': 'strength',
  'sort_order': 0,
  'document': {'title': title, 'minutes': 60},
};

Map<String, Object?> calendarJson() => {
  'from': '2026-11-02',
  'to': '2026-12-06',
  'workouts': [
    {
      'id': 'w-old',
      'title': 'Full Body A',
      'day': '2026-11-24',
      'started_at': '2026-11-24T07:00:00.000Z',
      'finished': true,
    },
    {
      'id': 'w-1',
      'title': 'Squat & Press',
      'day': '2026-12-04',
      'started_at': '2026-12-04T07:00:00.000Z',
      'finished': true,
    },
  ],
  'planned': [
    _planned('p-wed', '2026-12-02', 'Hinge & Pull'),
    _planned('p-fri', '2026-12-04', 'Squat & Press'),
    _planned('p-sun', '2026-12-06', 'Volume'),
  ],
  'notes': [
    {
      'id': 'n-fri',
      'day': '2026-12-04',
      'planned_session_id': null,
      'body': 'Keep every set at RIR 2.',
      'author_name': 'Maya Coach',
      'written_at': '2026-12-03T20:00:00.000Z',
      'read_at': '2026-12-04T06:00:00.000Z',
    },
    {
      'id': 'n-sun',
      'day': '2026-12-06',
      'planned_session_id': null,
      'body': 'Light day, leave two reps in the tank.',
      'author_name': 'Maya Coach',
      'written_at': '2026-12-05T08:00:00.000Z',
      'read_at': null,
    },
  ],
};

/// Records what the coach pages ask and write; [offline] makes every call
/// fail as without a connection.
class FakeCoachClientsApi implements CoachClientsApi {
  bool offline = false;

  /// Holds every answer until it completes: a server that does not reply.
  Completer<void>? hold;
  final writes = <String>[];
  final privateNotesOf = <String, List<PrivateNote>>{
    samId: [
      PrivateNote(
        id: 'pn-1',
        body: 'Left knee: check deep squats.',
        createdAt: DateTime.utc(2026, 11, 28),
        updatedAt: DateTime.utc(2026, 11, 28),
      ),
    ],
  };

  /// What [calendar] answers; a test may give the client other days.
  Map<String, Object?> Function() calendarAnswer = calendarJson;

  Future<void> _reach() async {
    await hold?.future;
    if (offline) throw const SyncFailure(SyncProblem.offline);
  }

  @override
  Future<CoachOverview> overview() async {
    await _reach();
    return CoachOverview.fromWire(overviewJson());
  }

  @override
  Future<ClientCalendar> calendar(
    String clientId,
    CalendarDay from,
    CalendarDay to,
  ) async {
    await _reach();
    return ClientCalendar.fromWire(calendarAnswer());
  }

  @override
  Future<void> writeDayNote(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String body,
    String? plannedSessionId,
  }) async {
    await _reach();
    writes.add('day $clientId ${day.toIso()} $body');
  }

  @override
  Future<void> deleteDayNote(String clientId, String id) async {
    await _reach();
    writes.add('delete day $clientId $id');
  }

  @override
  Future<List<PrivateNote>> privateNotes(String clientId) async {
    await _reach();
    return privateNotesOf[clientId] ?? const [];
  }

  @override
  Future<void> addPrivateNote(String clientId, String body) async {
    await _reach();
    writes.add('private $clientId $body');
  }

  @override
  Future<void> changePrivateNote(
    String clientId,
    String id,
    String body,
  ) async {
    await _reach();
    writes.add('change private $clientId $id $body');
  }

  @override
  Future<void> deletePrivateNote(String clientId, String id) async {
    await _reach();
    writes.add('delete private $clientId $id');
  }
}
