import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/choices/choice_edit.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';

/// Assistance bands for pull-ups: the stronger the band, the easier.
const assist = ChoiceScale(
  direction: ScaleDirection.easier,
  values: [
    ChoiceValue('Yellow', color: '#F9D648'),
    ChoiceValue('Green', color: '#3E9B4F'),
    ChoiceValue('Blue', color: '#3C6FD1', formerLabels: ['blue band']),
  ],
);

void main() {
  group('a list of values', () {
    test('finds a value by its label, also as it was before a rename', () {
      expect(assist.indexOf('green'), 1);
      expect(assist.indexOf(' Blue Band '), 2);
      expect(assist.indexOf('Red'), isNull);
      expect(assist.indexOf(null), isNull);
    });

    test('ranks values by how hard they are, by its direction', () {
      // Further down is easier: Yellow, the thinnest band, is hardest.
      expect(
        [for (final value in assist.values) assist.difficultyOf(value.label)],
        [2, 1, 0],
      );
      expect(assist.harderThan('Blue')?.label, 'Green');
      expect(assist.harderThan('Yellow'), isNull);
      expect(assist.easierThan('Yellow')?.label, 'Green');
      expect(assist.easiestFirst.map((v) => v.label), [
        'Blue',
        'Green',
        'Yellow',
      ]);

      final resist = withDirection(assist, ScaleDirection.harder);
      expect(resist.difficultyOf('Yellow'), 0);
      expect(resist.harderThan('Green')?.label, 'Blue');
    });

    test('reads back what it writes, in a generic shape', () {
      final json = assist.toJson();
      expect(json['laterIs'], 'easier');
      expect((json['values']! as List).first, {
        'label': 'Yellow',
        'color': '#F9D648',
      });
      final back = ChoiceScale.fromJson(json);
      expect(back.direction, ScaleDirection.easier);
      expect(back.values.last.formerLabels, ['blue band']);
      expect(ChoiceScale.fromJson(const {}).direction, ScaleDirection.harder);
    });
  });

  group('editing a list', () {
    test('adds values at the end and none without a label', () {
      final added = addChoice(assist, '  Red ', color: '#D94141');
      expect(added.values.last.label, 'Red');
      expect(identical(addChoice(assist, '   '), assist), isTrue);
    });

    test('a rename keeps the old label for the sets logged under it', () {
      final renamed = renameChoice(assist, 1, 'Green band');
      expect(renamed.values[1].label, 'Green band');
      expect(renamed.indexOf('Green'), 1);
      // Back to a former label: it is the label again, not a former one.
      final back = renameChoice(renamed, 1, 'green');
      expect(back.values[1].formerLabels, ['Green band']);
      expect(identical(renameChoice(assist, 1, ' '), assist), isTrue);
    });

    test('moves, recolours and removes values', () {
      expect(moveChoice(assist, 0, 2).values.map((v) => v.label), [
        'Green',
        'Blue',
        'Yellow',
      ]);
      expect(moveChoice(assist, 2, 0).values.first.label, 'Blue');
      expect(recolorChoice(assist, 0, null).values.first.color, isNull);
      expect(removeChoice(assist, 1).values.map((v) => v.label), [
        'Yellow',
        'Blue',
      ]);
    });
  });

  group('a slot logged by choice', () {
    const slot = Slot(id: 's', exerciseId: 'pullup');

    test('keeps its own copy of the list without the saved name', () {
      final picked = withChoices(slot, assist.copyWith(name: 'My bands'));
      expect(picked.inputMode, SetInputMode.choice);
      expect(picked.choiceScale.values.map((v) => v.label), [
        'Yellow',
        'Green',
        'Blue',
      ]);
      expect(picked.choices?.name, isNull);
      final back = Slot.fromJson(picked.toJson());
      expect(back.choiceScale.direction, ScaleDirection.easier);
    });

    test('keeps the list through set edits and a change of mode', () {
      final picked = withChoices(slot, assist);
      expect(addWorkingSet(picked).choices?.values, hasLength(3));
      final numeric = withInputMode(picked, SetInputMode.numeric);
      expect(numeric.choiceScale.isEmpty, isTrue);
      expect(
        withInputMode(numeric, SetInputMode.choice).choiceScale.values,
        hasLength(3),
      );
    });

    test('an input mode this version does not know reads as text', () {
      expect(SetInputMode.fromJson('levels'), SetInputMode.text);
      expect(SetInputMode.fromJson(null), SetInputMode.numeric);
      expect(SetInputMode.choice.isLoadText, isTrue);
      expect(SetInputMode.numeric.isLoadText, isFalse);
    });
  });
}
