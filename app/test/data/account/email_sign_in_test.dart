import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soretoday/data/account/auth_gateway.dart';
import 'package:soretoday/data/account/email_sign_in.dart';
import 'package:soretoday/data/account/review_sign_in.dart';

import '../../support/fake_auth.dart';

const _review = 'review@soretoday.app';

void main() {
  late FakeAuthGateway auth;
  late List<http.Request> requests;
  late Future<http.Response> Function() answer;

  setUp(() {
    auth = FakeAuthGateway();
    requests = [];
    answer = () async => http.Response('{"code":"123456"}', 200);
  });

  EmailSignIn signIn({String api = 'https://api.test'}) => EmailSignIn(
    auth,
    ReviewSignIn(
      api: Uri.parse(api),
      timeout: const Duration(milliseconds: 50),
      client: MockClient((request) {
        requests.add(request);
        return answer();
      }),
    ),
  );

  Matcher failsWith(SignInProblem problem) => throwsA(
    isA<SignInFailure>().having((f) => f.problem, 'problem', problem),
  );

  test('everyone else gets a mail and types its code, with no request '
      'more', () async {
    await signIn().sendCode('me@example.com');
    expect(auth.sentCodes, ['me@example.com']);
    await expectLater(
      signIn().verify('me@example.com', '80412975'),
      failsWith(SignInProblem.wrongCode),
    );
    await signIn().verify('me@example.com', '123456');
    expect(auth.current?.email, 'me@example.com');
    expect(requests, isEmpty);
  });

  test('the review account is mailed nothing and its code is swapped for a '
      'one-time code', () async {
    await signIn().sendCode(' Review@SoreToday.app');
    expect(auth.sentCodes, isEmpty);
    expect(requests, isEmpty);

    await signIn().verify(_review, '80412975');
    expect(
      requests.single.url,
      Uri.parse('https://api.test/v1/auth/review-sign-in'),
    );
    expect(jsonDecode(requests.single.body), {
      'email': _review,
      'code': '80412975',
    });
    expect(auth.current?.email, _review);
  });

  test('it asks a server under a path as well', () async {
    for (final api in ['https://a.test/api', 'https://a.test/api/']) {
      await signIn(api: api).verify(_review, '80412975');
      expect(requests.last.url.path, '/api/v1/auth/review-sign-in');
    }
  });

  test('a code the server does not take is a wrong code', () async {
    answer = () async => http.Response('{"code":"not_found"}', 404);
    await expectLater(
      signIn().verify(_review, '00000000'),
      failsWith(SignInProblem.wrongCode),
    );
    await expectLater(
      EmailSignIn(auth, null).verify(_review, '80412975'),
      failsWith(SignInProblem.wrongCode),
    );
    expect(auth.current, isNull);
  });

  test(
    'a server that fails or cannot be reached is not a wrong code',
    () async {
      answer = () async => http.Response('{"code":"sign_in_unavailable"}', 502);
      await expectLater(
        signIn().verify(_review, '80412975'),
        failsWith(SignInProblem.failed),
      );
      answer = () async => throw http.ClientException('no network');
      await expectLater(
        signIn().verify(_review, '80412975'),
        failsWith(SignInProblem.offline),
      );
      answer = () => Completer<http.Response>().future;
      await expectLater(
        signIn().verify(_review, '80412975'),
        failsWith(SignInProblem.offline),
      );
    },
  );
}
