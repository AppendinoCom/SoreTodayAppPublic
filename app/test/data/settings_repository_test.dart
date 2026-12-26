import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository settings;

  setUp(() {
    db = testDatabase();
    settings = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('keeps values of any JSON kind and overwrites by key', () async {
    await settings.put('units', 'kg');
    await settings.put('restSeconds', 90);
    await settings.put('units', 'lb');
    await settings.put('sound', {'on': true});
    expect(await settings.all(), {
      'units': 'lb',
      'restSeconds': 90,
      'sound': {'on': true},
    });
  });

  test('null forgets a setting', () async {
    await settings.put('units', 'kg');
    await settings.put('units', null);
    expect(await settings.all(), isEmpty);
  });
}
