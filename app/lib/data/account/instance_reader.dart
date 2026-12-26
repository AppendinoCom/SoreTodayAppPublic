import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/account/server_instance.dart';

/// Reads `GET /v1/instance` of the server at [api] and checks it. Throws
/// [InstanceFailure]: [InstanceProblem.unreachable] for no answer or an
/// answer that is not a Sore Today server.
Future<ServerInstance> readServerInstance(
  Uri api,
  http.Client client, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final base = api.path.endsWith('/') ? api : api.replace(path: '${api.path}/');
  final http.Response response;
  try {
    response = await client
        .get(
          base.resolve('v1/instance'),
          headers: {'accept': 'application/json'},
        )
        .timeout(timeout);
  } on TimeoutException {
    throw const InstanceFailure(InstanceProblem.unreachable);
  } on http.ClientException {
    throw const InstanceFailure(InstanceProblem.unreachable);
  }
  if (response.statusCode != 200) {
    throw const InstanceFailure(InstanceProblem.unreachable);
  }
  final Object? json;
  try {
    json = jsonDecode(response.body);
  } on FormatException {
    throw const InstanceFailure(InstanceProblem.unreachable);
  }
  return readInstance(json, api);
}
