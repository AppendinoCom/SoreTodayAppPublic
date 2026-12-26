import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/sync/sync_status.dart';

/// The access token of the signed-in account, and a way to renew it.
abstract interface class SessionTokens {
  /// The token to send now; `null` when nobody is signed in.
  Future<String?> accessToken();

  /// Renews the session after the server refused the token; `null` when
  /// that is not possible any more (the lifter must sign in again).
  Future<String?> refresh();
}

/// A call to the server that did not get through.
class SyncFailure implements Exception {
  const SyncFailure(this.problem, [this.detail, this.code]);

  final SyncProblem problem;
  final Object? detail;

  /// The server's machine-readable `code` of a refused call
  /// (`application/problem+json`), when it sent one.
  final String? code;

  @override
  String toString() => 'SyncFailure($problem, $detail, $code)';
}

/// Calls to the account's server as the signed-in lifter: JSON in and out,
/// the account's token as a bearer. A refused token is renewed once and
/// the call made again. No answer is [SyncProblem.offline], a refused
/// session [SyncProblem.signedOut], a capability the server withholds
/// [SyncProblem.notAllowed], any other refusal [SyncProblem.server] with
/// the status and the problem's `code`.
class AccountHttp {
  AccountHttp({
    required this.baseUrl,
    required this.tokens,
    required this._client,
    this.timeout = const Duration(seconds: 30),
  });

  final Uri baseUrl;
  final SessionTokens tokens;
  final Duration timeout;
  final http.Client _client;

  /// Calls [method] [path] (relative to [baseUrl]) and gives the JSON
  /// object it answered with, empty for an empty answer. [headers] go with
  /// the request, e.g. a coach's `X-SoreToday-Client`.
  Future<Map<String, Object?>> call(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String> headers = const {},
  }) async {
    final token = await tokens.accessToken();
    if (token == null) throw const SyncFailure(SyncProblem.signedOut);
    Future<http.Response> send(String token) =>
        _send(method, path, token, query, body, headers);
    var response = await send(token);
    if (response.statusCode == 401) {
      final renewed = await tokens.refresh();
      if (renewed == null) throw const SyncFailure(SyncProblem.signedOut);
      response = await send(renewed);
      if (response.statusCode == 401) {
        throw const SyncFailure(SyncProblem.signedOut);
      }
    }
    if (response.statusCode >= 300) {
      final code = _problemCode(response.body);
      throw SyncFailure(
        code == 'capability_required'
            ? SyncProblem.notAllowed
            : SyncProblem.server,
        response.statusCode,
        code,
      );
    }
    if (response.body.isEmpty) return const {};
    return (jsonDecode(response.body) as Map).cast<String, Object?>();
  }

  Future<http.Response> _send(
    String method,
    String path,
    String token,
    Map<String, String>? query,
    Object? body,
    Map<String, String> headers,
  ) async {
    final base = baseUrl.path.endsWith('/')
        ? baseUrl
        : baseUrl.replace(path: '${baseUrl.path}/');
    final request = http.Request(
      method,
      base.resolve(path).replace(queryParameters: query),
    )..headers.addAll(headers);
    request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    try {
      return await http.Response.fromStream(
        await _client.send(request).timeout(timeout),
      );
    } on TimeoutException catch (error) {
      throw SyncFailure(SyncProblem.offline, error);
    } on http.ClientException catch (error) {
      throw SyncFailure(SyncProblem.offline, error);
    }
  }
}

String? _problemCode(String body) {
  try {
    final json = jsonDecode(body);
    return json is Map && json['code'] is String
        ? json['code'] as String
        : null;
  } on FormatException {
    return null;
  }
}
