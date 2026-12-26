import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/export/plan_file.dart';
import '../../domain/export/share_link.dart';
import '../../domain/export/shared_plan.dart';

/// Why a link did not give a plan.
enum SharedLinkProblem {
  /// The server did not answer, or is not a Sore Today server.
  unreachable,

  /// The owner revoked the link, or it never existed.
  gone,

  /// The plan is of a newer app, or damaged.
  unsupported,
}

class SharedLinkFailure implements Exception {
  const SharedLinkFailure(this.problem);

  final SharedLinkProblem problem;

  @override
  String toString() => 'SharedLinkFailure($problem)';
}

/// Reads the plan behind [link] without an account: the page's web names
/// its API (`/.well-known/soretoday.json`), whose public endpoint gives the
/// plan. Works for a link of any server, also on a device-only app.
Future<SharedPlan> readSharedPlan(
  ShareLink link,
  http.Client client, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final discovery = await _getJson(client, link.discovery, timeout);
  final api = apiOfDiscovery(discovery.json);
  if (discovery.status != 200 || api == null) {
    throw const SharedLinkFailure(SharedLinkProblem.unreachable);
  }
  final base = api.path.endsWith('/') ? api : api.replace(path: '${api.path}/');
  final share = await _getJson(
    client,
    base.resolve('v1/public/shares/${link.slug}'),
    timeout,
  );
  if (share.status == 404) {
    throw const SharedLinkFailure(SharedLinkProblem.gone);
  }
  final json = share.json;
  if (share.status != 200 || json is! Map<String, Object?>) {
    throw const SharedLinkFailure(SharedLinkProblem.unreachable);
  }
  try {
    return SharedPlan.fromJson(json);
  } on PlanFormatException {
    throw const SharedLinkFailure(SharedLinkProblem.unsupported);
  } on TypeError {
    throw const SharedLinkFailure(SharedLinkProblem.unsupported);
  }
}

Future<({int status, Object? json})> _getJson(
  http.Client client,
  Uri url,
  Duration timeout,
) async {
  final http.Response response;
  try {
    response = await client
        .get(url, headers: {'accept': 'application/json'})
        .timeout(timeout);
  } on TimeoutException {
    throw const SharedLinkFailure(SharedLinkProblem.unreachable);
  } on http.ClientException {
    throw const SharedLinkFailure(SharedLinkProblem.unreachable);
  }
  try {
    return (status: response.statusCode, json: jsonDecode(response.body));
  } on FormatException {
    return (status: response.statusCode, json: null);
  }
}
