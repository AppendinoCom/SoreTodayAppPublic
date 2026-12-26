import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/program_resolver.dart';
import 'package:soretoday/domain/templates/plan_templates.dart';
import 'package:soretoday/domain/workout_sheet/effort.dart';

Map<String, Object?> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  final templates = PlanTemplates.fromJson(
    _read('assets/templates/plans.json'),
  );
  final library = {
    for (final exercise
        in _read('assets/library/exercises.json')['exercises']! as List)
      '$libraryIdPrefix${(exercise as Map<String, Object?>)['id']}',
  };

  test('the bundled templates read whole', () {
    expect(templates.routines, isNotEmpty);
    expect(templates.programs, isNotEmpty);
    final ids = [
      for (final routine in templates.routines) routine.id,
      for (final program in templates.programs) program.id,
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('every text is written in English', () {
    final texts = [
      for (final routine in templates.routines) ...[
        routine.name,
        routine.summary,
      ],
      for (final program in templates.programs) ...[
        program.name,
        program.summary,
        for (final day in program.days) ?day.name,
      ],
    ];
    for (final text in texts) {
      expect(text.of('en'), isNotEmpty);
    }
    // A language nobody wrote reads in English.
    expect(texts.first.of('de'), texts.first.of('en'));
  });

  test('every exercise is one of the bundled library', () {
    for (final routine in templates.routines) {
      expect(routine.slots, isNotEmpty, reason: routine.id);
      for (final slot in routine.slots) {
        expect(library, contains(slot.exerciseId), reason: routine.id);
        expect(slot.sets, isNotEmpty, reason: routine.id);
      }
    }
  });

  test('a routine template asks for no effort', () {
    for (final template in templates.routines) {
      for (final slot in template.slots) {
        expect(tracksRir(slot.sets), isFalse, reason: template.id);
      }
    }
  });

  test('a routine made from a template is the lifter\'s own', () {
    final template = templates.routines.first;
    var next = 0;
    final routine = template.build(
      id: 'mine',
      languageCode: 'en',
      newSlotId: () => 'slot-${++next}',
    );

    expect(routine.id, 'mine');
    expect(routine.name, template.name.of('en'));
    expect(routine.slots, hasLength(template.slots.length));
    expect(routine.slots.first.id, 'slot-1');
    expect({
      for (final slot in routine.slots) slot.id,
    }, hasLength(routine.slots.length));
    expect(
      [for (final slot in routine.slots) slot.exerciseId],
      [for (final slot in template.slots) slot.exerciseId],
    );
    expect(template.preview('en').name, template.name.of('en'));
  });

  test('a program template names its days and keeps slot ids apart', () {
    for (final template in templates.programs) {
      final days = templates.daysOf(template, 'en');
      expect(days, hasLength(template.days.length));
      final slotIds = [
        for (final day in days)
          for (final slot in day.slots) slot.id,
      ];
      expect(slotIds.toSet(), hasLength(slotIds.length), reason: template.id);
      for (final day in days) {
        expect(day.name, isNotEmpty, reason: template.id);
        expect(day.slots, isNotEmpty, reason: template.id);
      }
    }
  });

  test('a plain program template has no weeks and no effort target', () {
    final plain = templates.programs.firstWhere((p) => p.weekRirs.isEmpty);
    final program = templates.buildProgram(
      plain,
      id: 'own.plain',
      languageCode: 'en',
    );

    expect(program.id, 'own.plain');
    expect(program.weeks, isEmpty);
    expect(program.name, plain.name.of('en'));
    for (final day in program.days) {
      for (final slot in day.slots) {
        expect(tracksRir(slot.sets), isFalse);
      }
    }
  });

  test('a program template with weeks sets the effort of each week', () {
    final weekly = templates.programs.firstWhere((p) => p.weekRirs.isNotEmpty);
    final program = templates.buildProgram(
      weekly,
      id: 'own.weekly',
      languageCode: 'en',
    );

    expect(program.weeks, hasLength(weekly.weekRirs.length));
    expect(program.name, weekly.name.of('en'));
    for (final (index, rir) in weekly.weekRirs.indexed) {
      final day = resolveProgramDay(program, index + 1, program.days.first.id);
      for (final slot in day.slots) {
        final working = slot.sets.where((set) => set.type == SetType.working);
        expect(working, isNotEmpty);
        expect(working.every((set) => set.rir == rir), isTrue);
        // The rep targets of the template stay.
        expect(working.every((set) => set.reps != null), isTrue);
      }
    }
  });
}
