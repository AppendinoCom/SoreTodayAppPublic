import 'package:soretoday/data/coaching/client_plan_api.dart';
import 'package:soretoday/data/coaching/coach_people_api.dart';
import 'package:soretoday/data/sync/account_http.dart';
import 'package:soretoday/domain/coaching/client_plan.dart';
import 'package:soretoday/domain/coaching/client_workout_detail.dart';
import 'package:soretoday/domain/coaching/coach_people.dart';
import 'package:soretoday/domain/sync/sync_status.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import 'coach_fixtures.dart';

const coachUserId = '00000000-0000-4000-8000-0000000000c0';
const otherCoachId = '00000000-0000-4000-8000-0000000000c1';
const newLifterId = '00000000-0000-4000-8000-0000000000a9';

Map<String, Object?> person(String id, String member, String? name) => {
  'user_id': id,
  'member_id': member,
  'display_name': name,
};

Map<String, Object?> notificationsJson() => {
  'unread_count': 2,
  'notifications': [
    {
      'id': '10000000-0000-4000-8000-000000000001',
      'kind': 'workout_finished',
      'payload': {
        'client_user_id': samId,
        'client_display_name': 'Sam Client',
        'workout_id': 'w-1',
        'title': 'Squat & Press',
        'records': 2,
      },
      'created_at': '2026-12-04T07:50:00.000Z',
      'read_at': null,
    },
    {
      'id': '10000000-0000-4000-8000-000000000002',
      'kind': 'planned_missed',
      'payload': {
        'client_user_id': samId,
        'client_display_name': 'Sam Client',
        'title': 'Hinge & Pull',
        'day': '2026-12-02',
      },
      'created_at': '2026-12-02T23:59:59.000Z',
      'read_at': null,
    },
    {
      'id': '10000000-0000-4000-8000-000000000003',
      'kind': 'client_joined',
      'payload': {
        'client_user_id': rileyId,
        'client_member_id': 'RILEY234',
        'client_display_name': null,
      },
      'created_at': '2026-11-20T10:00:00.000Z',
      'read_at': '2026-11-21T10:00:00.000Z',
    },
  ],
};

List<Map<String, Object?>> relationshipsJson() => [
  {
    'id': 'rel-in',
    'status': 'pending',
    'initiated_by': 'coach',
    'created_at': '2026-12-04T10:00:00.000Z',
    'accepted_at': null,
    'ended_at': null,
    'coach': person(otherCoachId, 'HEADCOA2', 'Head Coach'),
    'client': person(coachUserId, 'MAYACOA2', 'Maya Coach'),
  },
  {
    'id': 'rel-out',
    'status': 'pending',
    'initiated_by': 'coach',
    'created_at': '2026-12-04T11:00:00.000Z',
    'accepted_at': null,
    'ended_at': null,
    'coach': person(coachUserId, 'MAYACOA2', 'Maya Coach'),
    'client': person(newLifterId, 'NEWLIFT2', null),
  },
  {
    'id': 'rel-$samId',
    'status': 'active',
    'initiated_by': 'invite',
    'created_at': '2026-11-20T10:00:00.000Z',
    'accepted_at': '2026-11-20T10:00:00.000Z',
    'ended_at': null,
    'coach': person(coachUserId, 'MAYACOA2', 'Maya Coach'),
    'client': person(samId, 'SAMCLIE2', 'Sam Client'),
  },
];

/// Records what the coach asks of people and invites.
class FakeCoachPeopleApi implements CoachPeopleApi {
  FakeCoachPeopleApi(this.log);

  final List<String> log;
  bool offline = false;
  var invitesNow = <CoachInvite>[
    CoachInvite(
      id: 'inv-1',
      status: InviteStatus.pending,
      createdAt: DateTime.utc(2026, 12, 1),
      expiresAt: DateTime.utc(2026, 12, 15),
    ),
    CoachInvite(
      id: 'inv-old',
      status: InviteStatus.expired,
      createdAt: DateTime.utc(2026, 10, 1),
      expiresAt: DateTime.utc(2026, 10, 15),
    ),
  ];

  Future<void> _reach() async {
    if (offline) throw const SyncFailure(SyncProblem.offline);
  }

  @override
  Future<String> userId() async {
    await _reach();
    return coachUserId;
  }

  @override
  Future<CoachNotifications> notifications() async {
    await _reach();
    return CoachNotifications.fromWire(notificationsJson());
  }

  @override
  Future<int> markRead({List<String>? ids}) async {
    await _reach();
    log.add('read ${ids?.join(',') ?? 'all'}');
    return 0;
  }

  @override
  Future<List<CoachRelationship>> relationships() async {
    await _reach();
    return [
      for (final json in relationshipsJson()) CoachRelationship.fromWire(json),
    ];
  }

  @override
  Future<void> accept(String relationshipId) async {
    await _reach();
    log.add('accept $relationshipId');
  }

  @override
  Future<void> decline(String relationshipId) async {
    await _reach();
    log.add('decline $relationshipId');
  }

  @override
  Future<void> end(String relationshipId) async {
    await _reach();
    log.add('end $relationshipId');
  }

  @override
  Future<void> request(String memberId) async {
    await _reach();
    if (memberId == 'NOPE-NOPE') {
      throw const SyncFailure(SyncProblem.server, 404, 'member_not_found');
    }
    log.add('request $memberId');
  }

  @override
  Future<List<CoachInvite>> invites() async {
    await _reach();
    return invitesNow;
  }

  @override
  Future<CoachInvite> createInvite() async {
    await _reach();
    log.add('invite');
    return CoachInvite(
      id: 'inv-new',
      status: InviteStatus.pending,
      createdAt: DateTime.utc(2026, 12, 5),
      expiresAt: DateTime.utc(2026, 12, 19, 12),
      url: 'http://localhost:5173/invite/tok-new',
    );
  }

  @override
  Future<void> revokeInvite(String id) async {
    await _reach();
    log.add('revoke $id');
  }
}

Map<String, Object?> _routineJson(String id, String name, String? folder) => {
  'id': id,
  'name': name,
  'folder_id': folder,
  'document': {
    'id': id,
    'name': name,
    'slots': [
      {
        'id': 's1',
        'exercise': 'lib.0025',
        'sets': [<String, Object?>{}, <String, Object?>{}, <String, Object?>{}],
      },
      {
        'id': 's2',
        'exercise': 'custom.unknown',
        'sets': [<String, Object?>{}, <String, Object?>{}],
      },
    ],
  },
};

Map<String, Object?> workoutJson() => {
  'id': 'w-1',
  'name': 'Squat & Press',
  'started_at': '2026-12-04T07:00:00.000Z',
  'completed_at': '2026-12-04T07:50:00.000Z',
  'note': 'Felt strong, knee fine.',
  'totals': {'work_sets': 3, 'volume': 1337.5, 'duration_seconds': 3000},
  'exercises': [
    {
      'exercise_id': 'lib.0025',
      'skipped': false,
      'sets': [
        {'type': 'warmup', 'weight': 60, 'reps': 5},
        {'type': 'working', 'weight': 87.5, 'reps': 5, 'rir': 2},
        {'type': 'working', 'weight': 90, 'reps': 5, 'rir': 1},
      ],
    },
  ],
};

Map<String, Object?> recordsJson() => {
  'exercises': [
    {
      'exerciseId': 'lib.0025',
      'name': 'Squat',
      'records': {
        'heaviestWeight': {
          'value': 90,
          'workoutId': 'w-1',
          'startedAt': '2026-12-04T07:00:00.000Z',
        },
        'mostReps': {
          'value': 8,
          'workoutId': 'w-old',
          'startedAt': '2026-11-24T07:00:00.000Z',
        },
      },
    },
  ],
};

/// Records what the coach changes in a client's plan.
class FakeClientPlanApi implements ClientPlanApi {
  FakeClientPlanApi(this.log);

  final List<String> log;
  bool offline = false;
  bool following = true;

  Future<void> _reach() async {
    if (offline) throw const SyncFailure(SyncProblem.offline);
  }

  @override
  Future<ClientPlan> plan(String clientId) async {
    await _reach();
    return ClientPlan(
      programs: [
        ClientProgram(
          id: 'coach.strength-block',
          name: 'Strength Block',
          days: const [],
          weeks: 0,
          run: following
              ? ProgramRunState(
                  programId: 'coach.strength-block',
                  cycle: 1,
                  active: true,
                  startedAt: DateTime.utc(2026, 11, 16),
                )
              : null,
        ),
        const ClientProgram(
          id: 'coach.hypertrophy-base',
          name: 'Hypertrophy Base',
          days: [],
          weeks: 0,
        ),
      ],
      routines: [
        ClientRoutine.fromWire(
          _routineJson('r-home', 'Home Full Body', 'f-home'),
        ),
        ClientRoutine.fromWire(_routineJson('r-a', 'Full Body A', null)),
      ],
      folders: const [ClientFolder(id: 'f-home', name: 'Home')],
    );
  }

  @override
  Future<ClientProgram> program(String clientId, String programId) async {
    await _reach();
    return ClientProgram.fromWire({
      'id': programId,
      'name': 'Strength Block',
      'document': {
        'id': programId,
        'name': 'Strength Block',
        'weeks': [
          <String, Object?>{},
          <String, Object?>{},
          <String, Object?>{},
          <String, Object?>{},
        ],
        'days': [
          _routineJson('a', 'Squat & Press', null)['document'],
          _routineJson('b', 'Hinge & Pull', null)['document'],
        ],
      },
    });
  }

  @override
  Future<void> deleteProgram(String clientId, String programId) async {
    await _reach();
    log.add('delete program $clientId $programId');
  }

  @override
  Future<void> deleteRoutine(String clientId, String routineId) async {
    await _reach();
    log.add('delete routine $clientId $routineId');
  }

  @override
  Future<void> deleteFolder(String clientId, String folderId) async {
    await _reach();
    log.add('delete folder $clientId $folderId');
  }

  @override
  Future<void> startRun(
    String clientId,
    String programId, {
    required CalendarDay startDay,
    bool restart = false,
  }) async {
    await _reach();
    log.add('start $clientId $programId ${startDay.toIso()} $restart');
  }

  @override
  Future<void> pauseRun(
    String clientId,
    String programId, {
    required bool paused,
  }) async {
    await _reach();
    log.add('pause $clientId $programId $paused');
  }

  @override
  Future<void> stopRun(String clientId, String programId) async {
    await _reach();
    log.add('stop $clientId $programId');
  }

  @override
  Future<void> putPlanned(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String kind,
    required Map<String, Object?> document,
    int? sortOrder,
  }) async {
    await _reach();
    log.add('plan $clientId ${day.toIso()} $kind $document');
  }

  @override
  Future<void> deletePlanned(String clientId, String id) async {
    await _reach();
    log.add('unplan $clientId $id');
  }

  @override
  Future<ClientWorkoutDetail> workout(String clientId, String workoutId) async {
    await _reach();
    return ClientWorkoutDetail.fromWire(workoutJson(), records: recordsJson());
  }

  @override
  Future<List<GivenResult>> give(GivenPlan plan, List<String> clientIds) async {
    await _reach();
    log.add('give ${plan.toWire()} ${clientIds.join(',')}');
    return [
      for (final id in clientIds)
        (
          clientId: id,
          programs: plan is GivenProgram ? 1 : 0,
          routines: plan is GivenRoutines ? plan.ids.length : 0,
          folders: plan is GivenFolder ? 1 : 0,
        ),
    ];
  }
}
