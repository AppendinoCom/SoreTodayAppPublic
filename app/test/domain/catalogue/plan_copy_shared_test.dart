import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/routine_folder_copy.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/update/pinned_defaults.dart';
import 'package:soretoday/domain/templates/plan_templates.dart';

import '../../support/shared_sheets.dart';

/// Ids n1, n2, … in the order they are asked for.
String Function() _numbered() {
  var count = 0;
  return () => 'n${++count}';
}

Map<String, Object?> _map(Object? json) => json! as Map<String, Object?>;

List<String> _texts(Object? json) => (json! as List<Object?>).cast<String>();

/// The cases the API reads too (`fixtures/plan-catalog-copy.json`).
void main() {
  final shared = sharedFixture('plan-catalog-copy');
  final folder = Program.fromJson(_map(shared['folderSource']));
  final program = Program.fromJson(_map(shared['programSource']));
  final templates = PlanTemplates.fromJson(_map(shared['templates']));

  group('a folder', () {
    for (final c in casesOf(shared, 'folders')) {
      test(c['name']! as String, () {
        final copy = copyOfRoutineFolder(
          folder,
          folderNames: _texts(c['taken']),
          newId: _numbered(),
        );
        expect({'id': copy.folder.id, 'name': copy.folder.name}, c['folder']);
        expect(
          [for (final each in copy.routines) each.toJson()],
          [for (final each in casesOf(c, 'routines')) each],
        );
      });
    }
  });

  group('a routine of a folder', () {
    for (final c in casesOf(shared, 'routines')) {
      test(c['name']! as String, () {
        final copy = copyOfFolderRoutine(
          folder,
          c['day']! as String,
          routineNames: _texts(c['taken']),
          newId: _numbered(),
        );
        expect(copy.toJson(), c['routine']);
        expect([
          for (final each in exercisesOfRoutine(copy, folder)) each.id,
        ], c['exercises']);
      });
    }
  });

  group('a program', () {
    for (final c in casesOf(shared, 'programs')) {
      test(c['name']! as String, () {
        final known = {
          for (final each in casesOf(c, 'known'))
            each['id']! as String: Exercise(
              id: each['id']! as String,
              name: 'Mine',
              note: each['note'] as String?,
              substitutionIds: _texts(each['subs']),
            ),
        };
        final own = withPinnedDefaults(program, known);
        expect(own.withExercises(const []).toJson(), c['program']);
        expect([
          for (final each in program.exercises)
            if (!known.containsKey(each.id)) each.id,
        ], c['exercises']);
      });
    }
  });

  group('a starter plan', () {
    for (final c in casesOf(shared, 'starters')) {
      test(c['name']! as String, () {
        final newId = _numbered();
        if (c['program'] case final Map<String, Object?> expected) {
          final own = templates.buildProgram(
            templates.programs.firstWhere((each) => each.id == c['id']),
            id: 'own.${newId()}',
            languageCode: 'en',
          );
          expect(own.toJson(), expected);
        }
        if (c['routine'] case final Map<String, Object?> expected) {
          final own = templates.routines
              .firstWhere((each) => each.id == c['id'])
              .build(id: newId(), languageCode: 'en', newSlotId: newId);
          expect(own.toJson(), expected);
        }
      });
    }
  });
}
