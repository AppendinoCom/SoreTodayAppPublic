import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/legacy/legacy_program_importer.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/plan/edit/apply_day_edit.dart';
import 'package:soretoday/domain/plan/edit/day_edit.dart';
import 'package:soretoday/domain/plan/edit/day_weeks.dart';
import 'package:soretoday/domain/plan/edit/edit_reach.dart';
import 'package:soretoday/domain/plan/edit/plan_problems.dart';
import 'package:soretoday/domain/plan/edit/program_parts.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/domain/program_file.dart';
import 'package:soretoday/domain/program_resolver.dart';

import '../../support/plan_builders.dart';

/// Real programs: an edit has to land in the weeks of its reach and leave
/// every other week, and every other day, exactly as it was.
final _fixtures = ['Custom-Program-Template.json'];

Program _load(String fixture) => importLegacyProgram(
  jsonDecode(File('test/fixtures/legacy/$fixture').readAsStringSync())
      as Map<String, Object?>,
).program;

/// The day with a new name, its last exercise first, the note of the
/// exercise that was first rewritten, one exercise more and, when there
/// are enough of them, one less.
Routine _edited(Routine day) {
  var draft = renameDay(day, '${day.name} (mine)');
  if (day.slots.length > 2) draft = removeSlot(draft, day.slots[1].id);
  draft = updateSlot(draft, withNote(addWorkingSet(day.slots.first), 'Mine'));
  draft = moveSlot(draft, draft.slots.length - 1, 0);
  return addSlot(draft, newSlot(id: 'own.${day.id}', exerciseId: 'own'));
}

void main() {
  for (final fixture in _fixtures) {
    group(fixture, () {
      final program = _load(fixture);
      final weekCount = weekCountOf(program);
      final week = weekCount ~/ 2 + 1;

      test('writing every day back as it reads changes no week', () {
        var rewritten = program;
        for (final day in program.days) {
          rewritten = rewriteDay(rewritten, day.id, {
            for (var number = 1; number <= weekCount; number++)
              number: DayState.of(resolveProgramDay(program, number, day.id)),
          });
        }
        for (final day in program.days) {
          expect(
            weekViews(rewritten, day.id),
            weekViews(program, day.id),
            reason: day.id,
          );
        }
        expect(problemsOfProgram(rewritten), isEmpty);
      });

      for (final reach in EditReach.values) {
        test('an edit of week $week reaches ${reach.name}', () {
          for (final day in program.days) {
            final shown = resolveProgramDay(program, week, day.id);
            if (shown.isRest) continue;
            final draft = _edited(shown);
            final plan = applyDayEdit(
              program: program,
              week: week,
              dayId: day.id,
              draft: draft,
              reach: reach,
            );
            // The file form is what gets stored.
            final saved = decodeProgramFile(encodeProgramFile(plan.program));
            final before = weekViews(program, day.id);
            final after = weekViews(saved, day.id);
            final reached = weeksInReach(
              reach,
              week: week,
              weekCount: weekCount,
            );
            expect(after[week - 1], dayView(draft), reason: day.id);
            for (var number = 1; number <= weekCount; number++) {
              final where = '${day.id}, week $number';
              final now = resolveProgramDay(saved, number, day.id);
              if (!reached.contains(number)) {
                expect(after[number - 1], before[number - 1], reason: where);
                continue;
              }
              expect(now.name, draft.name, reason: where);
              expect(slotIds(now), contains('own.${day.id}'), reason: where);
              if (shown.slots.length > 2) {
                expect(
                  slotIds(now),
                  isNot(contains(shown.slots[1].id)),
                  reason: where,
                );
              }
              final first = now.slots.where(
                (slot) => slot.id == shown.slots.first.id,
              );
              // A slot the week does not have is not brought into it.
              if (first.isNotEmpty) expect(first.single.note, 'Mine');
            }
            for (final other in program.days) {
              if (other.id == day.id) continue;
              expect(
                weekViews(saved, other.id),
                weekViews(program, other.id),
                reason: '${other.id} after editing ${day.id}',
              );
            }
            expect(problemsOfProgram(saved), isEmpty, reason: day.id);
          }
        });
      }
    });
  }
}
