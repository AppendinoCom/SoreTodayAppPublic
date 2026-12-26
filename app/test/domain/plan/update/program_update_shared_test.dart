import 'dart:convert';

import 'package:soretoday/domain/builtin/former_exercises.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/update/program_update.dart';
import 'package:soretoday/domain/plan/update/update_selection.dart';

import '../../../support/shared_answers.dart';
import '../../../support/shared_sheets.dart';

typedef _Json = Map<String, Object?>;

Program? _program(Object? json) =>
    json is _Json ? Program.fromJson(json) : null;

List<T> _list<T>(Object? json, T Function(_Json json) read) => [
  for (final each in json as List<Object?>? ?? const []) read(each! as _Json),
];

UpdateSelection _selection(Object? json) => switch (json) {
  {'left': final List<Object?> left, 'removed': final List<Object?> removed} =>
    UpdateSelection(
      left: left.cast<String>().toSet(),
      removed: removed.cast<String>().toSet(),
    ),
  _ => const UpdateSelection(),
};

/// The update as the API answers it.
_Json _told(ProgramUpdate update) => {
  'kind': update.kind.name,
  'canChoose': update.canChoose,
  'program': update.program,
  'original': update.original,
  'swaps': update.swaps,
  'changes': [
    for (final change in update.changes)
      {
        'field': change.field.name,
        'day': change.dayName,
        'slot': change.slotId,
        'exercise': change.exercise,
        'weeks': change.weeks,
        'from': change.from,
        'to': change.to,
      },
  ],
  'own': [
    for (final own in update.own)
      {
        'slot': own.slotId,
        'name': own.name,
        'day': own.dayName,
        'weeks': own.weeks,
      },
  ],
  'exercises': [
    for (final Exercise(
          :id,
          :name,
          :videoUrl,
          :note,
          :substitutionIds,
          :equipment,
        )
        in update.exercises.map((refresh) => refresh.to))
      {
        'id': id,
        'name': name,
        'video': videoUrl,
        'note': note,
        'subs': substitutionIds,
        'equipment': equipment,
      },
  ],
  'renames': [
    for (final (:from, :to) in update.renames) {'from': from, 'to': to},
  ],
  'formerSlots': update.formerSlots,
};

/// The API works out the same updates for the web
/// (`api/src/features/plan-catalog/updates/program-update.shared.test.ts`).
void main() => testSharedCases(
  'program-updates',
  sharedFixture('program-updates'),
  (json) => _told(
    planProgramUpdate(
      stored: _program(json['stored'])!,
      original: _program(json['original']),
      latest: _program(json['latest'])!,
      swaps: _list(json['swaps'], SlotChange.fromJson),
      known: {
        for (final each in _list(json['known'], Exercise.fromJson))
          each.id: each,
      },
      former: FormerExercises.decode(jsonEncode(json['former'] ?? const {})),
      others: _list(
        json['others'],
        (other) => (
          program: _program(other['program'])!,
          swaps: _list(other['swaps'], SlotChange.fromJson),
        ),
      ),
      cycle: json['cycle'] as int? ?? 1,
      selection: _selection(json['selection']),
    ),
  ),
);
