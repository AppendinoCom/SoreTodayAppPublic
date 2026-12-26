import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/after_lifting.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/model/slot.dart';

import 'shared_cases.dart';

final Json _file = sharedFile('cardio-sessions');

const _empty = Slot(id: 's', exerciseId: 'e');

/// What a slot stores of [blocks] or [segments].
Object? _setsOf(Slot slot) {
  final json = slot.toJson();
  return asJson({
    for (final key in const ['warmups', 'sets'])
      if (json[key] != null) key: json[key],
  });
}

void _expectSession(List<CardioBlock> blocks, Json expected) {
  expect(_setsOf(slotWithBlocks(_empty, blocks)), expected['sets']);
  expect(blocksSeconds(blocks), expected['seconds']);
}

void _expectPlanned(CardioSession session, Json expected) {
  final slot = cardioSlot(session, id: 's', exerciseId: 'e');
  expect(_setsOf(slot), expected['sets']);
  expect(session.estimatedSeconds(), expected['seconds']);
}

Object? _shapeOf(CardioBlock block) => switch (block) {
  StepBlock(:final kind) => {'step': kind.name},
  IntervalBlock(:final rounds, :final restAfterLast) => {
    'intervals': rounds,
    'rest_after_last': restAfterLast,
  },
};

CardioBlock _newBlock(String kind) => kind == 'intervals'
    ? newIntervalBlock()
    : newStepBlock(SegmentKind.values.byName(kind));

void main() {
  group('a template fills in the shared blocks', () {
    for (final c in casesOf(_file, 'templates')) {
      test('${c['template']} for ${c['minutes']} minutes', () {
        final template = CardioTemplate.values.byName(c['template']! as String);
        final blocks = templateBlocks(
          template,
          CardioModality.other,
          minutes: c['minutes']! as int,
        );
        expect(builtSessionType(template, blocks).name, c['type']);
        _expectSession(blocks, c);
      });
    }
  });

  group('a planned type starts as the shared session', () {
    for (final c in casesOf(_file, 'planned')) {
      test('${c['type']} on ${c['modality']}, ${c['minutes']} minutes', () {
        final session = buildSession(
          CardioSessionType.values.byName(c['type']! as String),
          CardioModality.ofId(c['modality'] as String?)!,
          minutes: c['minutes']! as int,
        );
        _expectPlanned(session, c);
      });
    }
    for (final c in casesOf(_file, 'after_lifting')) {
      test('after lifting, ${c['minutes']} minutes', () {
        _expectPlanned(
          afterLiftingSession(CardioModality.bike, c['minutes']! as int),
          c,
        );
      });
    }
  });

  group('a stored slot reads as the shared blocks and back', () {
    for (final c in casesOf(_file, 'stored')) {
      test('${c['name']}', () {
        final slot = Slot.fromJson({
          'id': 's',
          'exercise': 'e',
          ...c['slot']! as Json,
        });
        final blocks = blocksOfSets(slot.sets);
        expect(blocks.map(_shapeOf).toList(), c['blocks']);
        expect(templateOfBlocks(blocks).name, c['template']);
        expect(canRunBlocks(blocks), c['can_run']);
        _expectSession(blocks, c);
      });
    }
  });

  group('adding and moving a block gives the shared session', () {
    for (final c in casesOf(_file, 'changes')) {
      final move = c['move'] as Json?;
      test('${c['template']}: ${c['add'] ?? move}', () {
        final blocks = templateBlocks(
          CardioTemplate.values.byName(c['template']! as String),
          CardioModality.other,
          minutes: c['minutes']! as int,
        );
        _expectSession(
          move == null
              ? withBlockAdded(blocks, _newBlock(c['add']! as String))
              : withBlockMoved(
                  blocks,
                  move['from']! as int,
                  move['to']! as int,
                ),
          c,
        );
      });
    }
  });
}
