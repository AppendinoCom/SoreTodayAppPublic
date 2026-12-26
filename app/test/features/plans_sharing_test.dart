import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/export/app_backup.dart';
import 'package:soretoday/domain/export/plan_file.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/features/common/file_transfer.dart';

import '../support/file_transfer_app.dart';
import '../support/plan_builders.dart';
import '../support/test_database.dart';
import '../support/workouts_nav.dart';

Routine _routine(String id, String name) => Routine(
  id: id,
  name: name,
  slots: [planSlot('$id.s', exercise: 'lib.0025')],
);

RoutineBackup _backup(Routine routine) => RoutineBackup(
  routine: routine,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 2),
);

void main() {
  late AppDatabase db;

  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  Future<void> seedRoutines() async {
    final routines = RoutineRepository(db);
    await routines.save(_routine('r.upper', 'Upper'), at: fileTestNow);
    await routines.save(_routine('r.lower', 'Lower'), at: fileTestNow);
  }

  /// The page of all routines, over Workouts.
  Future<FileTransferApp> openRoutines(WidgetTester tester) async {
    final harness = FileTransferApp(tester, db);
    await harness.pump();
    await openRoutinesPage(tester);
    return harness;
  }

  Future<void> openMenu(FileTransferApp harness) =>
      harness.tap(find.byKey(const ValueKey('plans_menu')));

  bool showsNotice() =>
      find.byKey(const ValueKey('notice_text')).evaluate().isNotEmpty;

  testWidgets('routines the lifter ticks are shared as a plan file', (
    tester,
  ) async {
    await seedRoutines();
    final folders = RoutineFolderRepository(db);
    await folders.create('f', 'Four days', at: fileTestNow);
    await folders.save((await folders.shelf()).moveToFolder('r.upper', 'f'));
    final harness = await openRoutines(tester);
    await openMenu(harness);
    await harness.tap(find.text('Share routines…'));
    expect(find.text('Which routines?'), findsOneWidget);
    // Two routines may have one name; the folder tells which is which.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Four days'),
      ),
      findsOneWidget,
    );
    await harness.tap(find.text('Share 2 routines'));
    await harness.settle(() => harness.shared.isNotEmpty);

    final plan = decodePlanFile(harness.shared.single.readAsStringSync());
    expect(plan.kind, PlanKind.routines);
    expect([for (final r in plan.routines) r.routine.name], ['Upper', 'Lower']);
  });

  testWidgets('one routine is shared from its card', (tester) async {
    await seedRoutines();
    final harness = await openRoutines(tester);
    await harness.tap(find.byTooltip('Routine options'));
    await harness.tap(find.text('Share'));
    await harness.settle(() => harness.shared.isNotEmpty);

    final file = harness.shared.single;
    expect(file.path, endsWith('plan-upper-2026-12-05.json'));
    expect(decodePlanFile(file.readAsStringSync()).routines, hasLength(1));
  });

  testWidgets('a program is shared from the program library', (tester) async {
    await ProgramRepository(
      db,
    ).save(Program(id: 'own.p', name: 'Block', days: [_routine('d1', 'Day')]));
    final harness = FileTransferApp(tester, db);
    await harness.pump();
    await openProgramPage(tester);
    await harness.tap(find.byTooltip('Programs'));
    await harness.tap(find.byTooltip('Program options'));
    await harness.tap(find.text('Share'));
    await harness.settle(() => harness.shared.isNotEmpty);

    final plan = decodePlanFile(harness.shared.single.readAsStringSync());
    expect(plan.kind, PlanKind.program);
    expect(plan.programs.single.program.name, 'Block');
  });

  testWidgets('a plan file is shown, then merged into the routines', (
    tester,
  ) async {
    await seedRoutines();
    final harness = await openRoutines(tester);
    harness.pickedFile = encodePlanFile(
      routinesPlan(
        [
          _backup(_routine('r.upper', 'Upper v2')),
          _backup(_routine('r.pull', 'Pull')),
        ],
        const {},
        at: fileTestNow,
      ),
    );
    await openMenu(harness);
    await harness.tap(find.text('Import a plan file'));
    expect(harness.askedFor, [TextFileKind.json]);
    expect(find.text('Import this plan'), findsOneWidget);
    expect(find.text('2 routines'), findsOneWidget);

    await harness.tap(find.widgetWithText(FilledButton, 'Import'));
    await harness.settle(showsNotice);
    expect(find.text('Plan imported: 1 added, 1 updated'), findsOneWidget);
    final names = [
      for (final stored in await RoutineRepository(db).all())
        stored.routine.name,
    ];
    expect(names, ['Upper v2', 'Lower', 'Pull']);
  });

  testWidgets('a backup picked as a plan says where it belongs', (
    tester,
  ) async {
    final harness = await openRoutines(tester);
    harness.pickedFile = jsonEncode({'format': 'soretoday.backup'});
    await openMenu(harness);
    await harness.tap(find.text('Import a plan file'));
    await harness.settle(showsNotice);
    expect(
      find.text('This is a whole backup. Restore it in Settings → Data.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('share_confirm')), findsNothing);
  });
}
