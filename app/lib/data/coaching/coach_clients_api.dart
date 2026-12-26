import '../../domain/coaching/client_calendar.dart';
import '../../domain/coaching/coach_overview.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../sync/account_http.dart';

/// The coach's side of coaching on the account's server
/// (docs/adr/0005-coach-features.md): the clients, one client's calendar,
/// day notes written into the client's account and private notes. Online
/// only; every call throws [SyncFailure] when the server cannot be reached
/// or refuses.
abstract interface class CoachClientsApi {
  Future<CoachOverview> overview();

  Future<ClientCalendar> calendar(
    String clientId,
    CalendarDay from,
    CalendarDay to,
  );

  /// Writes the day note [id] of [clientId], new or changed.
  Future<void> writeDayNote(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String body,
    String? plannedSessionId,
  });

  Future<void> deleteDayNote(String clientId, String id);

  Future<List<PrivateNote>> privateNotes(String clientId);

  Future<void> addPrivateNote(String clientId, String body);

  Future<void> changePrivateNote(String clientId, String id, String body);

  Future<void> deletePrivateNote(String clientId, String id);
}

class HttpCoachClientsApi implements CoachClientsApi {
  HttpCoachClientsApi(this._http);

  final AccountHttp _http;

  /// A coach acts in a client's account with this header.
  static Map<String, String> _asCoachOf(String clientId) => {
    'X-SoreToday-Client': clientId,
  };

  @override
  Future<CoachOverview> overview() async =>
      CoachOverview.fromWire(await _http.call('GET', 'v1/coach/overview'));

  @override
  Future<ClientCalendar> calendar(
    String clientId,
    CalendarDay from,
    CalendarDay to,
  ) async => ClientCalendar.fromWire(
    await _http.call(
      'GET',
      'v1/coach/clients/$clientId/calendar',
      query: {'from': from.toIso(), 'to': to.toIso()},
    ),
  );

  @override
  Future<void> writeDayNote(
    String clientId, {
    required String id,
    required CalendarDay day,
    required String body,
    String? plannedSessionId,
  }) => _http.call(
    'PUT',
    'v1/day-notes/$id',
    body: {
      'day': day.toIso(),
      'body': body,
      'planned_session_id': plannedSessionId,
    },
    headers: _asCoachOf(clientId),
  );

  @override
  Future<void> deleteDayNote(String clientId, String id) =>
      _http.call('DELETE', 'v1/day-notes/$id', headers: _asCoachOf(clientId));

  @override
  Future<List<PrivateNote>> privateNotes(String clientId) async {
    final json = await _http.call('GET', 'v1/coach/clients/$clientId/notes');
    return [
      for (final item in json['notes'] as List? ?? const [])
        PrivateNote.fromWire((item as Map).cast<String, Object?>()),
    ];
  }

  @override
  Future<void> addPrivateNote(String clientId, String body) => _http.call(
    'POST',
    'v1/coach/clients/$clientId/notes',
    body: {'body': body},
  );

  @override
  Future<void> changePrivateNote(String clientId, String id, String body) =>
      _http.call(
        'PATCH',
        'v1/coach/clients/$clientId/notes/$id',
        body: {'body': body},
      );

  @override
  Future<void> deletePrivateNote(String clientId, String id) =>
      _http.call('DELETE', 'v1/coach/clients/$clientId/notes/$id');
}
