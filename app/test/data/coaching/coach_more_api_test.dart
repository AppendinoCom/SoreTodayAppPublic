import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/coaching/client_plan_api.dart';
import 'package:soretoday/data/coaching/coach_people_api.dart';
import 'package:soretoday/data/sync/account_http.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/coach_fixtures.dart';
import '../../support/coach_more_fixtures.dart';
import '../../support/sync_devices.dart';

void main() {
  final requests = <http.Request>[];

  /// Answers each path with what [answers] holds for it, else nothing.
  AccountHttp over(Map<String, Object?> answers, {int status = 200}) {
    requests.clear();
    return AccountHttp(
      baseUrl: Uri.parse('https://api.test/'),
      tokens: FakeTokens(),
      client: MockClient((request) async {
        requests.add(request);
        final answer = answers[request.url.path];
        return http.Response(answer == null ? '' : jsonEncode(answer), status);
      }),
    );
  }

  group('people', () {
    test('notifications, links and invites are the coach\'s own', () async {
      final api = HttpCoachPeopleApi(
        over({
          '/v1/coach/notifications': notificationsJson(),
          '/v1/coach/relationships': {'relationships': relationshipsJson()},
          '/v1/coach/invites': {'invites': <Object?>[]},
        }),
      );
      final inbox = await api.notifications();
      expect(inbox.unread, 2);
      expect(await api.relationships(), hasLength(3));
      await api.invites();
      expect(
        requests.every((r) => !r.headers.containsKey('X-SoreToday-Client')),
        isTrue,
      );
    });

    test('marks some read, or all without ids', () async {
      final api = HttpCoachPeopleApi(
        over({
          '/v1/coach/notifications/read': {'unread_count': 1},
        }),
      );
      expect(await api.markRead(ids: ['a']), 1);
      expect(jsonDecode(requests.single.body), {
        'ids': ['a'],
      });
      await api.markRead();
      expect(jsonDecode(requests.last.body), <String, Object?>{});
    });

    test('answers, withdraws and asks by member id', () async {
      final api = HttpCoachPeopleApi(over({}));
      await api.accept('r1');
      await api.decline('r2');
      await api.end('r3');
      await api.request('ABCD-EFGH');
      expect(
        [for (final r in requests) '${r.method} ${r.url.path}'],
        [
          'POST /v1/coach/relationships/r1/accept',
          'POST /v1/coach/relationships/r2/decline',
          'DELETE /v1/coach/relationships/r3',
          'POST /v1/coach/relationships/request',
        ],
      );
      expect(jsonDecode(requests.last.body), {'member_id': 'ABCD-EFGH'});
    });

    test('a new invite carries its address', () async {
      final api = HttpCoachPeopleApi(
        over({
          '/v1/coach/invites': {
            'id': 'i1',
            'email': null,
            'status': 'pending',
            'created_at': '2026-12-05T09:00:00.000Z',
            'expires_at': '2026-12-19T09:00:00.000Z',
            'accepted_at': null,
            'revoked_at': null,
            'relationship_id': null,
            'token': 'tok',
            'url': 'https://soretoday.app/invite/tok',
          },
        }, status: 201),
      );
      final invite = await api.createInvite();
      expect(invite.url, 'https://soretoday.app/invite/tok');
      await api.revokeInvite('i1');
      expect(requests.last.method, 'DELETE');
      expect(requests.last.url.path, '/v1/coach/invites/i1');
    });
  });

  group('a client\'s plan', () {
    test('every call acts in the client\'s account', () async {
      final api = HttpClientPlanApi(
        over({
          '/v1/programs': {
            'programs': [
              {'id': 'p1', 'name': 'Block', 'run': null},
            ],
          },
          '/v1/program-runs': {
            'runs': [
              {
                'program_id': 'p1',
                'program_name': 'Block',
                'cycle': 1,
                'is_active': true,
                'started_at': '2026-12-01T00:00:00.000000Z',
                'paused_at': null,
              },
            ],
          },
          '/v1/routines': {'routines': <Object?>[]},
          '/v1/routine-folders': {'folders': <Object?>[]},
          '/v1/settings': {
            'settings': [
              {'key': 'calendar.firstWeekday', 'value': 1},
            ],
          },
        }),
      );
      final plan = await api.plan(samId);
      expect(plan.following?.id, 'p1');
      // The start date picker begins the client's week on their Monday.
      expect(plan.firstWeekday, 1);
      await api.startRun(
        samId,
        'p1',
        startDay: CalendarDay(2026, 12, 7),
        restart: true,
      );
      await api.pauseRun(samId, 'p1', paused: true);
      await api.stopRun(samId, 'p1');
      await api.deleteRoutine(samId, 'r 1');
      await api.deletePlanned(samId, 'ps1');
      expect(
        requests.every((r) => r.headers['X-SoreToday-Client'] == samId),
        isTrue,
      );
      expect(
        [for (final r in requests.skip(5)) '${r.method} ${r.url.path}'],
        [
          'POST /v1/program-runs',
          'PATCH /v1/program-runs/p1',
          'DELETE /v1/program-runs/p1',
          'DELETE /v1/routines/r%201',
          'DELETE /v1/planned-sessions/ps1',
        ],
      );
      expect(jsonDecode(requests[5].body), {
        'program_id': 'p1',
        'start_day': '2026-12-07',
        'restart': true,
      });
    });

    test('a planned session is written whole', () async {
      final api = HttpClientPlanApi(over({}));
      await api.putPlanned(
        samId,
        id: 'ps1',
        day: CalendarDay(2026, 12, 8),
        kind: 'cardio',
        document: {
          'title': 'Easy run',
          'cardio': {'type': 'easy'},
        },
      );
      expect(requests.single.method, 'PUT');
      expect(jsonDecode(requests.single.body), {
        'day': '2026-12-08',
        'kind': 'cardio',
        'document': {
          'title': 'Easy run',
          'cardio': {'type': 'easy'},
        },
      });
    });

    test('a workout comes with the records it holds', () async {
      final api = HttpClientPlanApi(
        over({
          '/v1/workouts/w-1': workoutJson(),
          '/v1/stats/records': recordsJson(),
        }),
      );
      final workout = await api.workout(samId, 'w-1');
      expect(workout.records.map((r) => r.kind.name), ['heaviestWeight']);
      expect(workout.names['lib.0025'], 'Squat');
      expect(
        requests.every((r) => r.headers['X-SoreToday-Client'] == samId),
        isTrue,
      );
    });

    test('a plan is given as the coach, to the clients named', () async {
      final api = HttpClientPlanApi(
        over({
          '/v1/coach/assign': {
            'results': [
              {
                'client_user_id': samId,
                'programs': 0,
                'routines': 2,
                'folders': 0,
                'program_ids': <String>[],
                'routine_ids': ['a', 'b'],
                'folder_ids': <String>[],
              },
            ],
          },
        }),
      );
      final results = await api.give(const GivenRoutines(['a', 'b']), [samId]);
      expect(results.single.routines, 2);
      expect(
        requests.single.headers.containsKey('X-SoreToday-Client'),
        isFalse,
      );
      expect(jsonDecode(requests.single.body), {
        'routines': ['a', 'b'],
        'client_ids': [samId],
      });
    });
  });
}
