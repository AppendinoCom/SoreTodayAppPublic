import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/app.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/features/common/file_transfer.dart';

import 'first_start.dart';
import 'under_bars.dart';

final fileTestNow = DateTime.utc(2026, 12, 5, 9);

/// The exercise library, read straight from the file: the asset bundle
/// reads a file this large on another isolate, which a widget test's
/// clock does not wait for.
final libraryTextForTests = File(exerciseLibraryAsset).readAsStringSync();

/// The whole app on a phone-sized screen over [db], with the file picker,
/// the share sheet and the clock in the test's hands.
class FileTransferApp {
  FileTransferApp(this.tester, this.db, {this.overrides = const []});

  final WidgetTester tester;
  final AppDatabase db;

  /// More providers in the test's hands.
  final List<Override> overrides;

  /// The text of what the lifter "picks" when the app asks for a file.
  String? pickedFile;

  /// The kinds of file the app asked for, in order.
  final askedFor = <TextFileKind>[];

  /// Files handed to the share sheet.
  final shared = <File>[];

  Future<void> pump() async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...skipFirstStart,
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => fileTestNow),
          libraryTextProvider.overrideWithValue(
            () async => libraryTextForTests,
          ),
          pickTextFileProvider.overrideWithValue((kind) async {
            askedFor.add(kind);
            return pickedFile;
          }),
          shareDirectoryProvider.overrideWithValue(_temporaryDirectory),
          shareJsonFileProvider.overrideWithValue(
            (file, {origin}) async => shared.add(file),
          ),
          ...overrides,
        ],
        child: const SoreTodayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<Directory> _temporaryDirectory() async {
    final directory = Directory.systemTemp.createTempSync('share-test');
    addTearDown(() => directory.deleteSync(recursive: true));
    return directory;
  }

  Future<void> tap(Finder finder) async {
    await revealClear(tester, finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  /// Scrolls the first list on screen from its top until [finder] is
  /// built, then taps it.
  Future<void> scrollToAndTap(Finder finder) async {
    final list = find.byType(Scrollable).first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pump();
    for (var step = 0; step < 50 && finder.evaluate().isEmpty; step++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump();
    }
    await tap(finder);
  }

  /// Lets work on the database and on real files finish, which a pump
  /// alone does not wait for.
  Future<void> settle(bool Function() isDone) async {
    for (var round = 0; round < 200 && !isDone(); round++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(isDone(), isTrue, reason: 'the work did not finish');
  }
}
