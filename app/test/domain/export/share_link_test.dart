import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/export/share_link.dart';
import 'package:soretoday/domain/export/shared_plan.dart';

void main() {
  group('a pasted or opened link', () {
    test('takes the page of any server, with or without https', () {
      final link = parseShareLink(
        'https://web.example.com/p/73ivvfxaty?x=1#top',
      );
      expect(link?.slug, '73ivvfxaty');
      expect(link?.page.toString(), 'https://web.example.com/p/73ivvfxaty');
      expect(
        link?.discovery.toString(),
        'https://web.example.com/.well-known/soretoday.json',
      );
      expect(
        parseShareLink(' web.example.com/p/73ivvfxaty/ ')?.slug,
        '73ivvfxaty',
      );
    });

    test('takes the app scheme the web page opens', () {
      final link = parseShareLink(
        'com.techcloud.soretoday://plan?link=http%3A%2F%2Flocalhost%3A5173%2Fp%2Fx48y3k2f9q',
      );
      expect(link?.page.toString(), 'http://localhost:5173/p/x48y3k2f9q');
      expect(
        link?.discovery.toString(),
        'http://localhost:5173/.well-known/soretoday.json',
      );
    });

    test(
      'refuses plain http away from this device, other paths and bad slugs',
      () {
        expect(parseShareLink('http://web.example.com/p/73ivvfxaty'), isNull);
        expect(parseShareLink('https://web.example.com/library'), isNull);
        expect(parseShareLink('https://web.example.com/p/ABC'), isNull);
        expect(parseShareLink('https://web.example.com/p/73ivvfxat1'), isNull);
        expect(
          parseShareLink('com.techcloud.soretoday://login-callback?code=1'),
          isNull,
        );
        expect(parseShareLink('hello there'), isNull);
        expect(parseShareLink(''), isNull);
      },
    );

    test('calls only an API the discovery file names safely', () {
      expect(
        apiOfDiscovery({'api': 'https://api.example.com/'}).toString(),
        'https://api.example.com',
      );
      expect(
        apiOfDiscovery({'api': 'http://127.0.0.1:3000'}).toString(),
        'http://127.0.0.1:3000',
      );
      expect(apiOfDiscovery({'api': 'http://evil.example'}), isNull);
      expect(apiOfDiscovery({'web': 'x'}), isNull);
      expect(apiOfDiscovery('nope'), isNull);
    });
  });

  test('a shared plan shows its days by exercise name', () {
    final plan = jsonDecode(
      File('../fixtures/plan-files/routines-folder.json').readAsStringSync(),
    );
    final shared = SharedPlan.fromJson({
      'name': 'Home',
      'author_name': 'Demo Lifter',
      'summary': {'days': 2, 'weeks': 0, 'exercises': 3},
      'plan': plan,
      'exercises': {
        'lib.0001': {'name': 'Push-Up'},
      },
    });
    expect(shared.name, 'Home');
    expect(shared.author, 'Demo Lifter');
    expect(shared.isProgram, isFalse);
    expect(shared.days, hasLength(shared.plan.routines.length));
    expect(shared.plan.routineFolders.single.name, 'Home');
    expect(shared.days.first.exercises, isNotEmpty);
  });

  test('a bare loopback address is the local stack on http', () {
    // Typed without a scheme it was taken as https, and the TLS handshake
    // with the local http server never answered.
    final link = parseShareLink('localhost:5173/p/f5zjj9xqt3');
    expect(link?.page.toString(), 'http://localhost:5173/p/f5zjj9xqt3');
    expect(parseShareLink('soretoday.app/p/f5zjj9xqt3')?.page.scheme, 'https');
  });
}
