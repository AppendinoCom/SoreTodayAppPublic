import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/legacy_import_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/features/today/import_controller.dart';

import 'first_start.dart';
import 'legacy_export_fixture.dart';

/// The moment every test of the app happens at.
final testNow = DateTime.utc(2026, 12, 5, 9);

/// Fills [db] from the legacy export fixture: cycle 2 of program P (days
/// `d1` and `d2`, two weeks), week 1 day 1 done and week 2 day 1 begun.
Future<void> seedFixture(AppDatabase db) => LegacyImportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
).importExport(jsonEncode(legacyExportFixture), at: testNow);

/// The whole app on a phone-sized screen over [db], with a file picker
/// that hands out [file]. Opens on the tabs unless [firstStart] lets the
/// app decide whether to show the first-run setup.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  String? Function()? file,
  bool firstStart = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (!firstStart) ...skipFirstStart,
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => testNow),
        pickExportFileProvider.overrideWithValue(() async => file?.call()),
        ...overrides,
      ],
      child: const SoreTodayApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// A text inside the widget of type [T].
Finder textIn<T extends Widget>(String text) =>
    find.descendant(of: find.byType(T), matching: find.text(text));
