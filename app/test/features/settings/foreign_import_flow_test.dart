import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/file_transfer.dart';

import '../../domain/import/foreign_samples.dart';
import '../../support/file_transfer_app.dart';
import '../../support/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  bool shows(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  /// Opens Settings, then "Import from another app" with [app] chosen.
  Future<FileTransferApp> openImport(
    WidgetTester tester, {
    required String file,
    required String app,
  }) async {
    final harness = FileTransferApp(tester, db)..pickedFile = file;
    await harness.pump();
    await harness.tap(find.byIcon(Icons.person_outline_rounded));
    await harness.scrollToAndTap(
      find.byKey(const ValueKey('data_import_foreign')),
    );
    // Settings leads to the same chooser as the first-run setup.
    await harness.tap(find.text(app));
    await harness.tap(find.byKey(const ValueKey('src_choose_file')));
    await harness.settle(() => shows('ext_preview') || shows('ext_rejected'));
    return harness;
  }

  String rowValue(WidgetTester tester, String label) {
    final row = find.ancestor(of: find.text(label), matching: find.byType(Row));
    final texts = tester.widgetList<Text>(
      find.descendant(of: row.first, matching: find.byType(Text)),
    );
    return texts.last.data!;
  }

  testWidgets('a Hevy file is shown before it is saved, then summed up', (
    tester,
  ) async {
    final harness = await openImport(tester, file: hevyKg, app: 'Hevy');
    expect(harness.askedFor, [TextFileKind.csv]);

    expect(find.text('Import from Hevy'), findsOneWidget);
    expect(rowValue(tester, 'Workouts'), '2');
    expect(rowValue(tester, 'Sets'), '7');
    expect(rowValue(tester, 'Exercises found'), '2');
    // A value keeps to the right edge of its line.
    for (final label in ['Workouts', 'Dates']) {
      final row = find
          .ancestor(of: find.text(label), matching: find.byType(Row))
          .first;
      final value = find.descendant(of: row, matching: find.byType(Text)).last;
      expect(tester.getRect(value).right, tester.getRect(row).right);
    }
    expect(find.text('Not found in the library (2)'), findsOneWidget);
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Zercher Hold, Heavy'), findsOneWidget);
    // The file says kilograms; nothing to choose.
    expect(find.byKey(const ValueKey('ext_unit')), findsNothing);
    expect(await db.select(db.workouts).get(), isEmpty);

    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    expect(find.text('Import finished'), findsOneWidget);
    expect(find.text('Your Hevy history is in your log.'), findsOneWidget);
    expect(rowValue(tester, 'New workouts'), '2');
    expect(await db.select(db.workouts).get(), hasLength(2));

    await harness.tap(find.text('Done'));
    expect(find.byKey(const ValueKey('ext_preview')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the same file again adds nothing', (tester) async {
    final harness = await openImport(tester, file: hevyKg, app: 'Hevy');
    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    await harness.tap(find.text('Done'));

    await harness.scrollToAndTap(
      find.byKey(const ValueKey('data_import_foreign')),
    );
    await harness.tap(find.text('Hevy'));
    await harness.tap(find.byKey(const ValueKey('src_choose_file')));
    await harness.settle(() => shows('ext_preview'));
    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    expect(rowValue(tester, 'New workouts'), '0');
    expect(rowValue(tester, 'Already here, updated'), '2');
    expect(await db.select(db.workouts).get(), hasLength(2));
  });

  testWidgets('the preview and summary lay out in the dark theme', (
    tester,
  ) async {
    final settings = SettingsRepository(db);
    await settings.put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
    final harness = await openImport(tester, file: strongOld, app: 'Strong');

    expect(find.text('Import from Strong'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Weight unit'), findsOneWidget);
    expect(find.text('Import 2 workouts'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    expect(find.text('Import finished'), findsOneWidget);
    expect(find.text('New workouts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a file that does not say its unit is read in the one chosen', (
    tester,
  ) async {
    final harness = await openImport(tester, file: strongOld, app: 'Strong');
    expect(find.text('Weight unit'), findsOneWidget);

    await harness.tap(find.text('lb'));
    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));

    final weights = [
      for (final set in await db.select(db.loggedSets).get()) ?set.weight,
    ];
    // 315 lb, the deadlift, is 142.882 kg.
    expect(weights.any((weight) => (weight - 142.882).abs() < 0.001), isTrue);
  });

  testWidgets('a name not found can be pointed at a library exercise', (
    tester,
  ) async {
    // The app brings the library into the database when it starts.
    await tester.runAsync(
      () => ExerciseLibraryService(
        db,
        ExerciseRepository(db),
        SettingsRepository(db),
        () async => LibraryMatcher(decodeExerciseLibrary(libraryTextForTests)),
      ).sync(),
    );
    final harness = await openImport(tester, file: hevyKg, app: 'Hevy');
    // Plank comes first of the two.
    await harness.tap(find.text('Pick'));
    await tester.enterText(
      find.byKey(const Key('exercise_picker_search')),
      'Weighted Front Plank',
    );
    await tester.pumpAndSettle();
    await harness.tap(find.text('Weighted Front Plank').last);
    await harness.settle(
      () =>
          find.textContaining('as Weighted Front Plank').evaluate().isNotEmpty,
    );
    expect(rowValue(tester, 'New exercises of your own'), '1');

    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    final names = [
      for (final exercise in await db.select(db.exercises).get()) exercise.name,
    ];
    expect(names, contains('Zercher Hold, Heavy'));
    expect(names, isNot(contains('Plank')));
  });

  testWidgets('walks of a Fitbod file come in only when asked', (tester) async {
    final harness = await openImport(tester, file: fitbod, app: 'Fitbod');
    expect(rowValue(tester, 'Workouts'), '2');
    expect(
      find.text('2 workouts of the file are only a walk.'),
      findsOneWidget,
    );
    expect(find.text('Import 2 workouts'), findsOneWidget);
    // The names of Fitbod's own are known, all but one.
    expect(find.text('Not found in the library (1)'), findsOneWidget);

    await harness.tap(find.byKey(const ValueKey('ext_walks')));
    await harness.settle(
      () => find.text('Import 4 workouts').evaluate().isNotEmpty,
    );
    expect(rowValue(tester, 'Workouts'), '4');

    await harness.tap(find.byKey(const ValueKey('ext_walks')));
    await harness.settle(
      () => find.text('Import 2 workouts').evaluate().isNotEmpty,
    );
    await harness.tap(find.byKey(const ValueKey('ext_save')));
    await harness.settle(() => shows('ext_result'));
    expect(await db.select(db.workouts).get(), hasLength(2));
  });

  testWidgets('a file with nothing but walks has nothing to import yet', (
    tester,
  ) async {
    final walks = [
      for (final line in fitbod.split('\n'))
        if (!line.contains('Row') && !line.contains('Jack')) line,
    ].join('\n');
    final harness = await openImport(tester, file: walks, app: 'Fitbod');
    FilledButton save() =>
        tester.widget(find.byKey(const ValueKey('ext_save')));
    expect(save().onPressed, isNull);

    await harness.tap(find.byKey(const ValueKey('ext_walks')));
    await harness.settle(() => save().onPressed != null);
    expect(find.text('Import 2 workouts'), findsOneWidget);
  });

  testWidgets('a file of another app says what is wrong and how to go on', (
    tester,
  ) async {
    final harness = await openImport(tester, file: strongOld, app: 'Hevy');

    expect(find.text("This file can't be imported"), findsOneWidget);
    expect(
      find.textContaining('This is not a Hevy export: the column'),
      findsOneWidget,
    );
    expect(
      find.textContaining('It looks like an export from Strong.'),
      findsOneWidget,
    );

    harness.pickedFile = hevyKg;
    await harness.tap(find.text('Choose another file'));
    await harness.settle(() => shows('ext_preview'));
    expect(find.text('Import from Hevy'), findsOneWidget);
  });
}
