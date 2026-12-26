import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/sharing/shared_plan_reader.dart';
import 'package:soretoday/domain/export/share_link.dart';

void main() {
  final link = parseShareLink('http://localhost:5173/p/x48y3k2f9q')!;
  final plan = jsonDecode(
    File('../fixtures/plan-files/routines-folder.json').readAsStringSync(),
  );
  final asked = <String>[];

  http.Client server({
    String api = 'http://127.0.0.1:3000',
    int status = 200,
  }) => MockClient((request) async {
    asked.add(request.url.toString());
    if (request.headers.containsKey('authorization')) {
      return http.Response('no tokens here', 400);
    }
    if (request.url.path == '/.well-known/soretoday.json') {
      return http.Response(jsonEncode({'api': api}), 200);
    }
    return http.Response(
      jsonEncode({
        'name': 'Home',
        'summary': {'weeks': 0},
        'plan': plan,
        'exercises': <String, Object?>{},
      }),
      status,
    );
  });

  setUp(asked.clear);

  test(
    'finds the API from the page and reads the plan without a token',
    () async {
      final shared = await readSharedPlan(link, server());
      expect(shared.name, 'Home');
      expect(asked, [
        'http://localhost:5173/.well-known/soretoday.json',
        'http://127.0.0.1:3000/v1/public/shares/x48y3k2f9q',
      ]);
    },
  );

  test('a revoked link is gone, an unsafe API is never called', () async {
    await expectLater(
      readSharedPlan(link, server(status: 404)),
      throwsA(
        isA<SharedLinkFailure>().having(
          (f) => f.problem,
          'problem',
          SharedLinkProblem.gone,
        ),
      ),
    );
    await expectLater(
      readSharedPlan(link, server(api: 'http://evil.example')),
      throwsA(
        isA<SharedLinkFailure>().having(
          (f) => f.problem,
          'problem',
          SharedLinkProblem.unreachable,
        ),
      ),
    );
    expect(asked.where((url) => url.contains('evil')), isEmpty);
  });

  test('no answer is unreachable', () async {
    final down = MockClient((_) async => throw http.ClientException('down'));
    await expectLater(
      readSharedPlan(link, down),
      throwsA(
        isA<SharedLinkFailure>().having(
          (f) => f.problem,
          'problem',
          SharedLinkProblem.unreachable,
        ),
      ),
    );
  });
}
