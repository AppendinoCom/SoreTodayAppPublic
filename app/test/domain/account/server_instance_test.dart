import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/account/server_instance.dart';

Map<String, Object?> _document({
  int version = 1,
  String authUrl = 'https://ref.supabase.co',
  String? key = 'sb_publishable_x',
  List<String> providers = const ['email', 'google', 'facebook'],
  String source = 'https://git.example.test/soretoday',
}) => {
  'name': 'Gym Club',
  'api_version': version,
  'commit': null,
  'auth': {
    'kind': 'supabase',
    'url': authUrl,
    'publishable_key': key,
    'providers': providers,
  },
  'urls': {
    'web': 'https://web.example.test',
    'mcp': null,
    'account': 'https://web.example.test/profile/sync',
    'source': source,
  },
  'entitlements': {'mode': 'open'},
};

InstanceProblem? _problemOf(void Function() read) {
  try {
    read();
    return null;
  } on InstanceFailure catch (failure) {
    return failure.problem;
  }
}

void main() {
  final api = Uri.parse('https://api.example.test');

  group('the address the lifter types', () {
    test('becomes an https origin, without a trailing slash', () {
      expect(
        parseServerAddress(' api.example.test/ ').toString(),
        'https://api.example.test',
      );
      expect(
        parseServerAddress('https://api.example.test:8443/base/').toString(),
        'https://api.example.test:8443/base',
      );
    });

    test('may be plain http only to this device', () {
      expect(
        parseServerAddress('127.0.0.1:3001').toString(),
        'http://127.0.0.1:3001',
      );
      expect(
        parseServerAddress('http://localhost:3001').toString(),
        'http://localhost:3001',
      );
      expect(
        _problemOf(() => parseServerAddress('http://api.example.test')),
        InstanceProblem.insecure,
      );
      expect(
        _problemOf(() => parseServerAddress('http://192.168.1.5:3000')),
        InstanceProblem.insecure,
      );
    });

    test('is refused when empty or not an address', () {
      expect(_problemOf(() => parseServerAddress('  ')), InstanceProblem.empty);
      expect(
        _problemOf(() => parseServerAddress('not an address')),
        InstanceProblem.invalid,
      );
      expect(
        _problemOf(() => parseServerAddress('ftp://api.example.test')),
        InstanceProblem.invalid,
      );
    });
  });

  group('the server document', () {
    test('gives the name, sign-in and links, known sign-in methods only', () {
      final server = readInstance(_document(), api);
      expect(server.name, 'Gym Club');
      expect(server.host, 'api.example.test');
      expect(server.authUrl, Uri.parse('https://ref.supabase.co'));
      expect(server.signInMethods, {'email', 'google'});
      expect(server.webUrl, Uri.parse('https://web.example.test'));
      expect(server.sourceUrl, Uri.parse('https://git.example.test/soretoday'));
      final kept = ServerInstance.fromJson(server.toJson());
      expect(kept, server);
      expect(kept?.webUrl, server.webUrl);
    });

    test('is refused with an http address anywhere but this device', () {
      expect(
        _problemOf(
          () =>
              readInstance(_document(authUrl: 'http://ref.example.test'), api),
        ),
        InstanceProblem.insecure,
      );
      expect(
        _problemOf(
          () => readInstance(_document(source: 'http://git.example.test'), api),
        ),
        InstanceProblem.insecure,
      );
      final local = readInstance(
        _document(authUrl: 'http://127.0.0.1:54321'),
        Uri.parse('http://127.0.0.1:3001'),
      );
      expect(local.authUrl.port, 54321);
    });

    test('is refused when its version is outside what the app knows', () {
      expect(
        _problemOf(() => readInstance(_document(version: 2), api)),
        InstanceProblem.tooNew,
      );
      expect(
        _problemOf(() => readInstance(_document(version: 0), api)),
        InstanceProblem.tooOld,
      );
    });

    test(
      'is refused without a key to sign in with, or when it is no server',
      () {
        expect(
          _problemOf(() => readInstance(_document(key: null), api)),
          InstanceProblem.noSignIn,
        );
        expect(
          _problemOf(() => readInstance({'status': 'ok'}, api)),
          InstanceProblem.unreachable,
        );
        expect(
          _problemOf(() => readInstance('<html>', api)),
          InstanceProblem.unreachable,
        );
      },
    );
  });
}
