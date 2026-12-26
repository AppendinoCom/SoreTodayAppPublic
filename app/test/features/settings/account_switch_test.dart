import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/account/account_providers.dart';
import 'package:soretoday/data/account/auth_gateway.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/sync/sync_api.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/sync/erased_part.dart';
import 'package:soretoday/domain/sync/sync_collection.dart';
import 'package:soretoday/domain/sync/sync_rows.dart';
import 'package:soretoday/features/settings/account/account_controller.dart';

import '../../support/fake_auth.dart';
import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

const _library = '''
{"version": "v1", "exercises": [
  {"id": "0025", "name": "Barbell Bench Press", "muscles": ["Chest"],
   "equipment": ["barbell"]},
  {"id": "0294", "name": "Dumbbell Biceps Curl", "muscles": ["Biceps"],
   "equipment": ["dumbbell"]}
]}''';
const _bench = 'lib.0025';
const _curl = 'lib.0294';
const _video = 'https://example.com/bench';

/// A server whose pull waits for [beforePull]: it goes over the network,
/// what the phone does meanwhile does not.
class _SlowPull implements SyncApi {
  _SlowPull(this._api);

  final SyncApi _api;
  Future<void> Function() beforePull = () async {};

  @override
  Future<PullPage> pull(int cursor, {int limit = 1000}) async {
    await beforePull();
    return _api.pull(cursor, limit: limit);
  }

  @override
  Future<PushAnswer> push(List<SyncRow> rows) => _api.push(rows);

  @override
  Future<void> erase(Set<ErasedPart> parts) => _api.erase(parts);

  @override
  Future<bool> deleteAccount() => _api.deleteAccount();
}

ProviderContainer _appOn(
  TestDevice device, {
  AuthGateway? auth,
  SyncApi? api,
}) => ProviderContainer(
  overrides: [
    databaseProvider.overrideWithValue(device.db),
    libraryTextProvider.overrideWithValue(() async => _library),
    exerciseLinksTextProvider.overrideWithValue(() async => '{}'),
    authGatewayProvider.overrideWithValue(auth),
    syncApiProvider.overrideWithValue(api),
    syncDebounceProvider.overrideWithValue(Duration.zero),
  ],
);

Future<void> _until(Future<bool> Function() done) async {
  for (var i = 0; i < 400 && !await done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(await done(), isTrue);
}

Future<Set<String>> _gymsOn(TestDevice device) async => {
  for (final gym in await device.db.select(device.db.gyms).get()) gym.id,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeSyncServer server;
  late TestDevice phone;
  late _SlowPull api;
  late ProviderContainer app;
  late AccountController controller;

  AccountState state() => app.read(accountControllerProvider);

  // The new account has a gym and a video on a library exercise. The
  // phone has a gym of the account that was signed in before.
  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.now().toUtc());
    final web = TestDevice(server);
    addTearDown(web.close);
    final webApp = _appOn(web);
    addTearDown(webApp.dispose);
    await web.signIn(user: 'new');
    await webApp.read(exerciseLibraryServiceProvider).sync();
    await ExerciseRepository(web.db).setVideoUrl(_bench, _video);
    await GymRepository(web.db).save(const Gym(id: 'new-gym', name: 'New'));
    await web.sync();

    phone = TestDevice(server);
    addTearDown(phone.close);
    api = _SlowPull(phone.api);
    app = _appOn(
      phone,
      api: api,
      auth: FakeAuthGateway(
        signedIn: const AccountUser(id: 'new', email: 'new@example.com'),
      ),
    );
    addTearDown(app.dispose);
    await app.read(exerciseLibraryServiceProvider).sync();
    await phone.account.adopt('old', sendAll: false);
    await GymRepository(phone.db).save(const Gym(id: 'old-gym', name: 'Old'));

    keepExerciseLibraryCurrent(app);
    controller = app.read(accountControllerProvider.notifier);
    await _until(() async => state().mustChoose);
  });

  test('another account takes and sends nothing before the choice', () async {
    await controller.syncNow();
    expect(await _gymsOn(phone), {'old-gym'});
    expect(await phone.account.owner(), 'old');
    expect(server.has(SyncCollection.gyms, 'old-gym'), isFalse);
  });

  test('signing out again leaves the phone as it was', () async {
    await controller.choose(replace: false);
    await _until(() async => state().user == null);
    expect(await _gymsOn(phone), {'old-gym'});
    expect(await phone.account.owner(), 'old');
  });

  test('replacing brings all of the new account and nothing of the old '
      'one', () async {
    // The library comes back while the server is still answering.
    api.beforePull = () => _until(
      () async =>
          (await ExerciseRepository(phone.db).all()).keys.contains(_curl),
    );
    await controller.choose(replace: true);

    expect(await phone.account.owner(), 'new');
    expect(await _gymsOn(phone), {'new-gym'});
    final exercises = await ExerciseRepository(phone.db).all();
    expect(exercises[_bench]!.videoUrl, _video);

    await controller.syncNow();
    expect(server.has(SyncCollection.gyms, 'old-gym'), isFalse);
    expect(server.live(SyncCollection.exercises, _bench)!['video_url'], _video);
    expect(await phone.store.outbox(), isEmpty);
  });

  test(
    'the whole library is back even when the server answers first',
    () async {
      await phone.account.replaceWith('new');
      await phone.sync();
      await app.read(exerciseLibraryServiceProvider).sync();

      final exercises = await ExerciseRepository(phone.db).all();
      expect(exercises.keys, containsAll([_bench, _curl]));
      expect(exercises[_bench]!.videoUrl, _video);
    },
  );
}
