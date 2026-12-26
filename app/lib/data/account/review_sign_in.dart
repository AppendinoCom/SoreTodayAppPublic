import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/site_links.dart';
import 'auth_gateway.dart';

/// Whether [email] is the demo account of App Review and Google Play.
bool isReviewEmail(String email) =>
    email.trim().toLowerCase() == SiteLinks.reviewEmail;

/// Swaps the code the stores' reviewers were given for a one-time code of
/// their demo account (`REVIEW_LOGIN_CODE` in api/.env.example).
class ReviewSignIn {
  const ReviewSignIn({
    required this._api,
    required this._client,
    this.timeout = const Duration(seconds: 30),
  });

  /// The server's address.
  final Uri _api;
  final http.Client _client;

  final Duration timeout;

  /// The one-time code for the [typed] one; `null` when the server does
  /// not take it.
  Future<String?> codeFor(String email, String typed) async {
    final base = _api.path.endsWith('/') ? _api.path : '${_api.path}/';
    final http.Response response;
    try {
      response = await _client
          .post(
            _api.replace(path: '${base}v1/auth/review-sign-in'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'code': typed}),
          )
          .timeout(timeout);
    } on Exception catch (error) {
      throw SignInFailure(SignInProblem.offline, error.runtimeType);
    }
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw SignInFailure(SignInProblem.failed, response.statusCode);
    }
    return switch (jsonDecode(response.body)) {
      {'code': final String code} => code,
      _ => null,
    };
  }
}
