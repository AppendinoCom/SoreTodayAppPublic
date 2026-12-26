import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/program_file.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../support/free_app.dart';
import '../support/plan_picker.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

/// Every program of the catalogue on the way a lifter takes: found among
/// the ready-made plans, looked at, started and open.
void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  final index = BuiltInIndex.merged([
    for (final collection in builtInCollections)
      BuiltInIndex.fromJson(
        jsonDecode(File('$collection/$builtInIndexFile').readAsStringSync())
            as Map<String, Object?>,
        collection: collection,
      ),
  ]);

  // The originals the public copies stand for train the same; what a lifter
  // who has one sees is in built_in_programs_test.dart.
  for (final entry in index.programs) {
    if (entry.publicCopy != null) continue;
    testWidgets('${entry.name} can be started and opened', (tester) async {
      final program = decodeProgramFile(File(entry.asset).readAsStringSync());
      final first = program.days.first;
      final names = {
        for (final each in program.exercises) each.id: each.name.trim(),
      };
      await pumpFreeApp(tester, db);
      await openPlanPickerByTap(tester);
      await openPlan(tester, entry.name);
      final unit = entry.cycleDays == null ? 'Week' : 'Cycle';
      expect(find.text('$unit 1 of ${program.weeks.length}'), findsOneWidget);
      expect(find.text(first.name), findsOneWidget);
      expect(find.textContaining('Unknown exercise'), findsNothing);

      await tapOn(tester, find.text('Start program'));

      expect(find.text('${entry.name} is now your program'), findsOneWidget);
      final run = (await ProgramRepository(db).activeRun())!;
      expect(run.program.id, entry.id);
      expect(find.byType(BottomSheet), findsNothing);
      // The program is open. Once the notice is gone from over it, so is
      // its first day, with its exercises.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      await tapOn(tester, find.text(first.name).last);
      final slot = resolveProgramDay(program, 1, first.id).slots.first;
      expect(find.text(names[slot.exerciseId]!), findsWidgets);
      expect(find.textContaining('Unknown exercise'), findsNothing);
      await closeApp(tester);
    });
  }
}
