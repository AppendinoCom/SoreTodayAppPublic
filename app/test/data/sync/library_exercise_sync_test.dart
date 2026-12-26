import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/sync/sync_scope.dart';

import '../../support/fake_sync_server.dart';
import '../../support/sync_devices.dart';

const squat = Exercise(
  id: 'lib.squat',
  name: 'Squat',
  source: ExerciseSource.library,
  primaryMuscles: ['Quads'],
);
const video = 'https://example.com/squat';

void main() {
  late FakeSyncServer server;
  late TestDevice phone;
  late TestDevice tablet;

  setUp(() async {
    server = FakeSyncServer(now: () => DateTime.utc(2030));
    phone = TestDevice(server);
    tablet = TestDevice(server);
    for (final device in [phone, tablet]) {
      await ExerciseRepository(device.db).restoreAll([squat]);
      await device.signIn();
    }
    await ExerciseRepository(phone.db).setVideoUrl(squat.id, video);
    await phone.sync();
    await tablet.sync();
  });
  tearDown(() async {
    await phone.close();
    await tablet.close();
  });

  Future<String?> videoOn(TestDevice device) async =>
      (await ExerciseRepository(device.db).all())[squat.id]!.videoUrl;

  test('a video removed from a library exercise is gone on the other '
      'device too', () async {
    expect(await videoOn(tablet), video);

    await ExerciseRepository(tablet.db).setVideoUrl(squat.id, null);
    await tablet.sync();
    await phone.sync();
    expect(await videoOn(phone), isNull);
    expect(await phone.store.outbox(), isEmpty);
  });

  test('the library as it came never goes up', () async {
    await ExerciseRepository(tablet.db).setVideoUrl(squat.id, null);
    await tablet.sync();
    final sent = server.pushes.length;

    // A new version of the library writes every exercise again.
    await ExerciseRepository(tablet.db).restoreAll([squat]);
    await tablet.sync();
    expect(server.pushes, hasLength(sent));
    expect(await tablet.store.libraryChanges(), isEmpty);
  });

  test('what the account holds of the library is forgotten with it', () async {
    expect(await phone.store.libraryChanges(), {squat.id});
    expect(
      (await SettingsRepository(phone.db).all()).keys,
      contains(libraryChangesKey),
    );
    await phone.account.adopt('another', sendAll: false);
    expect(await phone.store.libraryChanges(), isEmpty);
  });
}
