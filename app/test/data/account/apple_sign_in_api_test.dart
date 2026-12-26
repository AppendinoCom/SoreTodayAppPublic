import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/account/apple_sign_in_api.dart';
import 'package:soretoday/data/sync/account_http.dart';

import '../../support/sync_devices.dart';

void main() {
  test('hands over the code with the app it belongs to', () async {
    final requests = <http.Request>[];
    final api = AppleSignInApi(
      AccountHttp(
        baseUrl: Uri.parse('https://api.test'),
        tokens: FakeTokens(),
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('', 204);
        }),
      ),
      appId: () async => 'com.soretoday.app',
    );
    await api.handOver('code-1');
    expect(requests.single.method, 'POST');
    expect(
      requests.single.url,
      Uri.parse('https://api.test/v1/account/apple-sign-in'),
    );
    expect(requests.single.headers['authorization'], 'Bearer token-1');
    expect(jsonDecode(requests.single.body), {
      'code': 'code-1',
      'client_id': 'com.soretoday.app',
    });
  });
}
