import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/progress_reference_repository.dart';
import 'package:soretoday/data/tips_repository.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late ProgressReferenceRepository references;

  setUp(() {
    db = testDatabase();
    references = ProgressReferenceRepository(db);
  });

  tearDown(() => db.close());

  test('an exercise has no reference until one is set', () async {
    expect(await references.of('press'), isNull);
  });

  test(
    'a reference is stored per exercise and replaced by a later one',
    () async {
      final first = DateTime.utc(2026, 11, 1, 9);
      final second = DateTime.utc(2026, 12, 5, 9);

      await references.put('press', first);
      await references.put('row', first);
      await references.put('press', second);

      expect(await references.of('press'), second);
      expect(await references.of('row'), first);
    },
  );

  test('putting none takes the reference away, and only that one', () async {
    final at = DateTime.utc(2026, 12, 5, 9);
    await references.put('press', at);
    await references.put('row', at);

    await references.put('press', null);

    expect(await references.of('press'), isNull);
    expect(await references.of('row'), at);
  });

  test('the tips read the reference that was set', () async {
    final at = DateTime.utc(2026, 12, 5, 9);
    await references.put('press', at);

    final history = await TipsRepository(db).load({'press', 'row'});

    expect(history.resets, {'press': at});
  });
}
