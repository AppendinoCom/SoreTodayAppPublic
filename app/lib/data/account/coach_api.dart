import '../../domain/coaching/plan_manager.dart';
import '../sync/account_http.dart';

/// The lifter's coaching profile as the server reports it.
class CoachProfile {
  const CoachProfile({
    required this.coach,
    required this.clients,
    required this.coachMode,
  });

  static CoachProfile fromWire(Map<String, Object?> json) => CoachProfile(
    coach: PlanManager.fromProfileWire(json),
    clients: (json['clients'] as num?)?.toInt() ?? 0,
    coachMode: json['coach_mode'] == true,
  );

  /// The coach who manages the lifter's plan; `null` when none does.
  final PlanManager? coach;

  /// How many clients the lifter coaches.
  final int clients;

  /// "I'm a coach" as the server reads it: the setting, or any client.
  final bool coachMode;
}

/// A coach's invite as the lifter it was sent to sees it before accepting.
class InvitePreview {
  const InvitePreview({required this.coach, required this.alreadyConnected});

  /// The coach as their name or, without one, their member id.
  final String coach;
  final bool alreadyConnected;
}

/// The lifter's own coaching profile on the account's server.
abstract interface class CoachApi {
  /// The coach who manages the lifter's plan now; `null` when none does.
  /// Throws [SyncFailure] when the server cannot be reached or refuses.
  Future<PlanManager?> planManager();

  Future<CoachProfile> profile();

  /// Ends the coaching link [relationshipId]; the coach is told.
  Future<void> endLink(String relationshipId);

  Future<InvitePreview> previewInvite(String token);

  /// Accepts the invite: its coach manages the lifter's plan from now on.
  Future<void> acceptInvite(String token);
}

String _personName(Object? person) {
  if (person is! Map) return '';
  final name = person['display_name'];
  if (name is String && name.trim().isNotEmpty) return name.trim();
  return person['member_id'] as String? ?? '';
}

/// [CoachApi] over HTTP: `GET /v1/coach/profile`, whose `coach` is the
/// lifter's active coach, and the invite and link calls of coaching.
class HttpCoachApi implements CoachApi {
  HttpCoachApi(this._http);

  final AccountHttp _http;

  @override
  Future<PlanManager?> planManager() async => (await profile()).coach;

  @override
  Future<CoachProfile> profile() async =>
      CoachProfile.fromWire(await _http.call('GET', 'v1/coach/profile'));

  @override
  Future<void> endLink(String relationshipId) =>
      _http.call('DELETE', 'v1/coach/relationships/$relationshipId');

  @override
  Future<InvitePreview> previewInvite(String token) async {
    final json = await _http.call(
      'POST',
      'v1/coach/invites/preview',
      body: {'token': token},
    );
    return InvitePreview(
      coach: _personName(json['coach']),
      alreadyConnected: json['already_connected'] == true,
    );
  }

  @override
  Future<void> acceptInvite(String token) =>
      _http.call('POST', 'v1/coach/invites/accept', body: {'token': token});
}
