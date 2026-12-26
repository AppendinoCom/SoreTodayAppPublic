import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';
import 'package:soretoday/domain/builtin/program_categories.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/plan/day_range.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

BuiltInProgram _entry(
  String id,
  String collection, {
  String name = 'Plan',
  ProgramType type = ProgramType.program,
}) => BuiltInProgram(
  id: id,
  name: name,
  file: '$id.json',
  collection: collection,
  daysPerWeek: const DayRange(3),
  weekCount: type == ProgramType.routines ? 0 : 8,
  categories: ProgramCategories(type: type),
);

void main() {
  test('the categories are written and read back', () {
    const categories = ProgramCategories(
      type: ProgramType.specialization,
      levels: [ExperienceLevel.intermediate, ExperienceLevel.advanced],
      audience: ProgramAudience.women,
      goals: [ProgramGoal.shortOnTime],
      splits: [ProgramSplit.pushPullLegs],
      equipment: ['cable'],
      visibility: ProgramVisibility.everyone,
    );
    expect(
      ProgramCategories.fromJson(categories.toJson()).toJson(),
      categories.toJson(),
    );
  });

  test('a program that does not say who may get it is its owner\'s', () {
    final categories = ProgramCategories.fromJson(const {});
    expect(categories.visibility, ProgramVisibility.owner);
    expect(categories.type, ProgramType.program);
    expect(categories.levels, isEmpty);
  });

  test('the equipment is what the planned exercises need', () {
    final program =
        Program.fromJson({
          'id': 'p',
          'name': 'P',
          'days': [
            {
              'id': 'd1',
              'name': 'Day',
              'slots': [
                for (final (index, id) in ['squat', 'row', 'curl'].indexed)
                  {'id': 's$index', 'exercise': id, 'sets': <Object?>[]},
              ],
            },
          ],
          'weeks': [<String, Object?>{}],
        }).withExercises(const [
          Exercise(id: 'squat', name: 'Squat', equipment: ['barbell']),
          Exercise(id: 'row', name: 'Row', equipment: ['cable']),
          Exercise(id: 'curl', name: 'Curl', equipment: ['cable']),
          // Offered as a substitution only.
          Exercise(id: 'press', name: 'Press', equipment: ['machine']),
        ]);
    expect(plannedEquipmentOf(program), ['cable', 'barbell']);
  });

  test('two collections make one list, the first one wins an id', () {
    final merged = BuiltInIndex.merged([
      BuiltInIndex([_entry('a', 'one', name: 'First')]),
      BuiltInIndex([_entry('a', 'two'), _entry('b', 'two')]),
    ]);
    expect(
      [for (final program in merged.programs) (program.name, program.asset)],
      [('First', 'one/a.json'), ('Plan', 'two/b.json')],
    );
  });

  test('a folder of routines is in the index, but among no programs', () {
    final index = BuiltInIndex.merged([
      BuiltInIndex([_entry('a', 'one')]),
      BuiltInIndex([
        _entry('b', 'two', type: ProgramType.routines),
        _entry('c', 'two', type: ProgramType.specialization),
      ]),
    ]);
    List<String> ids(List<BuiltInProgram> entries) => [
      for (final entry in entries) entry.id,
    ];
    expect(ids(index.programs), ['a', 'c']);
    expect(ids(index.routineFolders), ['b']);
    // Written and read back, it is still there.
    final read = BuiltInIndex.fromJson(index.toJson(), collection: 'all');
    expect(ids(read.entries), ['a', 'b', 'c']);
    expect(ids(read.routineFolders), ['b']);
  });
}
