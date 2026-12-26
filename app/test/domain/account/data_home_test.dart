import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/account/account_capabilities.dart';
import 'package:soretoday/domain/account/data_home.dart';
import 'package:soretoday/domain/account/server_instance.dart';

final _other = ServerInstance(
  api: Uri.parse('https://api.example.test'),
  name: 'Gym Club',
  authUrl: Uri.parse('https://ref.supabase.co'),
  publishableKey: 'sb_publishable_x',
  signInMethods: const {'email'},
);

void main() {
  test('the choice is kept as JSON and read back', () {
    final at = DateTime.utc(2026, 12, 21, 1);
    final choice = DataHomeChoice(
      DataHome.otherServer,
      server: _other,
      checkedAt: at,
    );
    final read = DataHomeChoice.fromJson(choice.toJson())!;
    expect(read.home, DataHome.otherServer);
    expect(read.server, _other);
    expect(read.checkedAt, at);
    expect(DataHomeChoice.fromJson({'home': 'device'})!.home, DataHome.device);
    expect(DataHomeChoice.fromJson({'home': 'moon'}), isNull);
    expect(DataHomeChoice.fromJson({'home': 'otherServer'}), isNull);
  });

  test('nothing kept: a build with its own server goes on with it', () {
    expect(
      initialChoice(null, buildHasServer: true).home,
      DataHome.defaultServer,
    );
    expect(initialChoice(null, buildHasServer: false).home, DataHome.device);
    expect(
      initialChoice(DataHomeChoice.device, buildHasServer: true).home,
      DataHome.device,
    );
  });

  test('another server is the same place only at the same address', () {
    final again = DataHomeChoice(DataHome.otherServer, server: _other);
    expect(
      again.sameAs(DataHomeChoice(DataHome.otherServer, server: _other)),
      isTrue,
    );
    final elsewhere = ServerInstance(
      api: Uri.parse('https://api.elsewhere.test'),
      name: 'Gym Club',
      authUrl: _other.authUrl,
      publishableKey: _other.publishableKey,
      signInMethods: _other.signInMethods,
    );
    expect(
      again.sameAs(DataHomeChoice(DataHome.otherServer, server: elsewhere)),
      isFalse,
    );
    expect(DataHomeChoice.device.sameAs(DataHomeChoice.defaultServer), isFalse);
    expect(serverOf(DataHomeChoice.device, _other), isNull);
    expect(serverOf(DataHomeChoice.defaultServer, _other), _other);
  });

  test('a capability is off only when the server says so', () {
    final capabilities = AccountCapabilities.fromJson({
      'mode': 'open',
      'capabilities': [
        {'name': 'sync', 'granted': false, 'source': null, 'until': null},
        {'name': 'api', 'granted': true, 'source': 'instance', 'until': null},
        {'name': 'later', 'granted': false},
      ],
    });
    expect(capabilities.withholds(Capability.sync), isTrue);
    expect(capabilities.withholds('api'), isFalse);
    expect(capabilities.withholds(Capability.coach), isFalse);
    expect(capabilities.withholds('later'), isTrue);
  });
}
