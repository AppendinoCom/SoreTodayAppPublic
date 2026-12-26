import '../../domain/coaching/coach_people.dart';
import '../sync/account_http.dart';

/// Coaching around people on the account's server
/// (docs/adr/0005-coach-features.md): notifications, requests and links,
/// and invite links. Online only; every call throws [SyncFailure] when the
/// server cannot be reached or refuses.
abstract interface class CoachPeopleApi {
  /// The lifter's own user id, to tell requests sent from those received.
  Future<String> userId();

  Future<CoachNotifications> notifications();

  /// Marks [ids] read, or all when `null`; gives the unread left.
  Future<int> markRead({List<String>? ids});

  Future<List<CoachRelationship>> relationships();

  Future<void> accept(String relationshipId);

  Future<void> decline(String relationshipId);

  /// Ends a link, or withdraws a request the coach sent.
  Future<void> end(String relationshipId);

  /// Asks the lifter with [memberId] to become a client.
  Future<void> request(String memberId);

  Future<List<CoachInvite>> invites();

  /// A new invite link; its [CoachInvite.url] is the address to send.
  Future<CoachInvite> createInvite();

  Future<void> revokeInvite(String id);
}

class HttpCoachPeopleApi implements CoachPeopleApi {
  HttpCoachPeopleApi(this._http);

  final AccountHttp _http;

  @override
  Future<String> userId() async =>
      (await _http.call('GET', 'v1/coach/profile'))['user_id']! as String;

  @override
  Future<CoachNotifications> notifications() async =>
      CoachNotifications.fromWire(
        await _http.call('GET', 'v1/coach/notifications'),
      );

  @override
  Future<int> markRead({List<String>? ids}) async {
    final json = await _http.call(
      'POST',
      'v1/coach/notifications/read',
      body: {'ids': ?ids},
    );
    return (json['unread_count'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<List<CoachRelationship>> relationships() async => [
    for (final item
        in (await _http.call('GET', 'v1/coach/relationships'))['relationships']
                as List? ??
            const [])
      CoachRelationship.fromWire((item as Map).cast()),
  ];

  @override
  Future<void> accept(String relationshipId) =>
      _http.call('POST', 'v1/coach/relationships/$relationshipId/accept');

  @override
  Future<void> decline(String relationshipId) =>
      _http.call('POST', 'v1/coach/relationships/$relationshipId/decline');

  @override
  Future<void> end(String relationshipId) =>
      _http.call('DELETE', 'v1/coach/relationships/$relationshipId');

  @override
  Future<void> request(String memberId) => _http.call(
    'POST',
    'v1/coach/relationships/request',
    body: {'member_id': memberId},
  );

  @override
  Future<List<CoachInvite>> invites() async => [
    for (final item
        in (await _http.call('GET', 'v1/coach/invites'))['invites'] as List? ??
            const [])
      CoachInvite.fromWire((item as Map).cast()),
  ];

  @override
  Future<CoachInvite> createInvite() async => CoachInvite.fromWire(
    await _http.call('POST', 'v1/coach/invites', body: const {}),
  );

  @override
  Future<void> revokeInvite(String id) =>
      _http.call('DELETE', 'v1/coach/invites/$id');
}
