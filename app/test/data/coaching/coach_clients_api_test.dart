import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/coaching/coach_clients_api.dart';
import 'package:soretoday/data/coaching/coach_clients_providers.dart';
import 'package:soretoday/data/sync/account_http.dart';
import 'package:soretoday/domain/sync/sync_status.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/coach_fixtures.dart';
import '../../support/sync_devices.dart';

void main() {
  final requests = <http.Request>[];

  HttpCoachClientsApi over(Object? answer, {int status = 200}) {
    requests.clear();
    return HttpCoachClientsApi(
      AccountHttp(
        baseUrl: Uri.parse('https://api.test/'),
        tokens: FakeTokens(),
        client: MockClient((request) async {
          requests.add(request);
          return http.Response(
            answer == null ? '' : jsonEncode(answer),
            status,
          );
        }),
      ),
    );
  }

  test('reads the overview', () async {
    final overview = await over(overviewJson()).overview();
    expect(requests.single.url.path, '/v1/coach/overview');
    expect(overview.clients, hasLength(2));
  });

  test('asks the calendar for the days given', () async {
    await over(calendarJson())
        .calendar(samId, CalendarDay(2026, 11, 2), CalendarDay(2026, 12, 6));
    final url = requests.single.url;
    expect(url.path, '/v1/coach/clients/$samId/calendar');
    expect(url.queryParameters, {'from': '2026-11-02', 'to': '2026-12-06'});
  });

  test('writes a day note into the client account as the coach', () async {
    await over(null, status: 204).writeDayNote(
      samId,
      id: 'n-1',
      day: CalendarDay(2026, 12, 6),
      body: 'Light day',
    );
    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.url.path, '/v1/day-notes/n-1');
    expect(request.headers['X-SoreToday-Client'], samId);
    expect(jsonDecode(request.body), {
      'day': '2026-12-06',
      'body': 'Light day',
      'planned_session_id': null,
    });
  });

  test('deletes a day note as the coach', () async {
    await over(null, status: 204).deleteDayNote(samId, 'n-1');
    expect(requests.single.method, 'DELETE');
    expect(requests.single.headers['X-SoreToday-Client'], samId);
  });

  test(
    'private notes go to the coach own endpoints, no client header',
    () async {
      final api = over({
        'notes': [
          {
            'id': 'pn-1',
            'body': 'Knee',
            'created_at': '2026-11-28T10:00:00.000Z',
            'updated_at': '2026-11-29T10:00:00.000Z',
          },
        ],
      });
      final notes = await api.privateNotes(samId);
      expect(notes.single.body, 'Knee');
      expect(requests.single.url.path, '/v1/coach/clients/$samId/notes');
      expect(
        requests.single.headers.containsKey('X-SoreToday-Client'),
        isFalse,
      );
      await api.changePrivateNote(samId, 'pn-1', 'Knee is fine');
      expect(requests.last.method, 'PATCH');
      expect(jsonDecode(requests.last.body), {'body': 'Knee is fine'});
    },
  );

  group('loadKeeping', () {
    test('keeps the answer', () async {
      int? kept;
      final loaded = await loadKeeping(() async => 2, (v) => kept = v, 1);
      expect((loaded.value, loaded.offline, kept), (2, false, 2));
    });

    test('without a connection gives what was loaded last', () async {
      final loaded = await loadKeeping<int>(
        () => throw const SyncFailure(SyncProblem.offline),
        (_) {},
        1,
      );
      expect((loaded.value, loaded.offline), (1, true));
    });

    test('a refusal of the server is no connection problem', () {
      expect(
        loadKeeping<int>(
          () => throw const SyncFailure(SyncProblem.server, 500),
          (_) {},
          1,
        ),
        throwsA(isA<SyncFailure>()),
      );
    });
  });
}
