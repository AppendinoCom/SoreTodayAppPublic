import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/body_providers.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_photo_providers.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/legacy_import_service.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/features/settings/about_sections.dart';
import 'package:soretoday/features/settings/data_files.dart';
import 'package:soretoday/features/settings/settings_screen.dart';

import '../../support/legacy_export_fixture.dart';
import '../../support/first_start.dart';
import '../../support/under_bars.dart';

final testNow = DateTime.utc(2026, 12, 5, 9);

/// The app on a phone-sized screen over [db], opened on the Settings tab,
/// with the file picker, the share sheet and the clock in the test's hands.
class SettingsHarness {
  SettingsHarness(this.tester, this.db, {this.overrides = const []});

  final WidgetTester tester;
  final AppDatabase db;

  /// More providers in the test's hands (the account, say).
  final List<Override> overrides;

  /// What the lifter "picks" when the app asks for a file.
  String? pickedFile;

  /// Files handed to the share sheet.
  final shared = <File>[];
  Directory? _directory;

  Future<void> pump() async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...skipFirstStart,
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => testNow),
          pickDataFileProvider.overrideWithValue(() async => pickedFile),
          backupDirectoryProvider.overrideWithValue(_temporaryDirectory),
          // No photo folders, so deleting everything does no real file work.
          for (final folder in [
            progressPhotoFolderProvider,
            exercisePhotoFolderProvider,
          ])
            folder.overrideWithValue(
              () async => throw const FileSystemException('No photo folder'),
            ),
          shareFileProvider.overrideWithValue(
            (file, {origin}) async => shared.add(file),
          ),
          appVersionProvider.overrideWith(
            (ref) async => (version: '1.2.3', build: '45'),
          ),
          ...overrides,
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
    await openTab(Icons.person_outline_rounded);
  }

  Future<Directory> _temporaryDirectory() async {
    final directory = Directory.systemTemp.createTempSync('settings-test');
    _directory = directory;
    addTearDown(() => directory.deleteSync(recursive: true));
    return directory;
  }

  Future<void> openTab(IconData icon) async {
    await tester.tap(find.byIcon(icon));
    await tester.pumpAndSettle();
  }

  /// Scrolls the settings list, from its top, until [finder] can be tapped.
  Future<void> reveal(Finder finder) async {
    final list = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pump();
    // Rows further down are built only once the list gets near them.
    for (var step = 0; step < 50 && finder.evaluate().isEmpty; step++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump();
    }
    await revealClear(tester, finder.first);
    await tester.pumpAndSettle();
  }

  /// Brings [finder] into view and taps it.
  Future<void> tap(Finder finder) async {
    await reveal(finder);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> tapRow(String key) => tap(find.byKey(ValueKey(key)));

  /// Lets work on real files finish, which a pump alone does not wait for.
  Future<void> settleFiles(bool Function() isDone) async {
    for (var round = 0; round < 100 && !isDone(); round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(isDone(), isTrue, reason: 'the file work did not finish');
    expect(_directory, isNotNull);
  }

  Future<Map<String, Object?>> storedSettings() => SettingsRepository(db).all();
}

/// Puts the legacy fixture (program P in cycle 2, four workouts) into [db].
Future<void> importLegacyFixture(AppDatabase db) => LegacyImportService(
  db,
  ExerciseRepository(db),
  ProgramRepository(db),
  WorkoutRepository(db),
).importExport(jsonEncode(legacyExportFixture), at: DateTime.utc(2026, 3));
