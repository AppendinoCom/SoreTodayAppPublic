import '../sync/account_http.dart';

/// Tells the account's server about a Sign in with Apple, so deleting the
/// account can also end it at Apple.
class AppleSignInApi {
  AppleSignInApi(this._http, {required this._appId});

  final AccountHttp _http;

  /// The bundle id of this app: Apple's code belongs to it.
  final Future<String> Function() _appId;

  /// Hands over the one-time [code] of a sign-in; Apple takes it for five
  /// minutes.
  Future<void> handOver(String code) async => _http.call(
    'POST',
    'v1/account/apple-sign-in',
    body: {'code': code, 'client_id': await _appId()},
  );
}
