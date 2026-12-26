import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/notes/note_order.dart';

ExerciseNote _note(String text, int day, {int? order}) => ExerciseNote(
  exerciseId: 'press',
  text: text,
  createdAt: DateTime.utc(2026, 11, day),
  sortOrder: order,
);

List<String> _texts(Iterable<ExerciseNote> notes) => [
  for (final note in notes) note.text,
];

void main() {
  group('orderedNotes', () {
    test('notes never placed stand newest first, as before', () {
      expect(
        _texts(orderedNotes([_note('a', 1), _note('b', 3), _note('c', 2)])),
        ['b', 'c', 'a'],
      );
    });

    test('placed notes go by their place, unplaced ones after', () {
      final notes = [
        _note('new from an old app', 9),
        _note('second', 2, order: 1),
        _note('first', 1, order: 0),
      ];
      expect(_texts(orderedNotes(notes)), [
        'first',
        'second',
        'new from an old app',
      ]);
    });
  });

  group('moving a note', () {
    test('moves it and places every note whose place changed', () {
      final stored = orderedNotes([
        _note('a', 3),
        _note('b', 2),
        _note('c', 1),
      ]);
      final moved = movedNote(stored, 2, 0);
      expect(_texts(moved), ['c', 'a', 'b']);
      final saved = notesToPlace(moved, stored);
      expect(
        [for (final n in saved) (n.text, n.sortOrder)],
        [('c', 0), ('a', 1), ('b', 2)],
      );
    });

    test('saves only what changed once the notes are placed', () {
      final stored = [
        _note('a', 1, order: 0),
        _note('b', 2, order: 1),
        _note('c', 3, order: 2),
      ];
      final saved = notesToPlace(movedNote(stored, 1, 2), stored);
      expect(
        [for (final n in saved) (n.text, n.sortOrder)],
        [('c', 1), ('b', 2)],
      );
    });

    test('an index out of range changes nothing', () {
      final stored = [_note('a', 1, order: 0)];
      expect(notesToPlace(movedNote(stored, 3, 0), stored), isEmpty);
    });

    test('keeps the text and when it was written', () {
      final note = _note('a', 1);
      final placed = note.placedAt(2);
      expect(placed.text, 'a');
      expect(placed.createdAt, note.createdAt);
      expect(placed.sortOrder, 2);
    });
  });

  group('adding a note', () {
    test('goes first and moves the others down one place', () {
      final stored = [
        _note('chosen', 1, order: 0),
        _note('other', 2, order: 1),
      ];
      final added = addNoteFirst(stored, _note('new', 5));
      expect(added.note.sortOrder, 0);
      expect(added.note.text, 'new');
      expect(
        [for (final n in added.placed) (n.text, n.sortOrder)],
        [('chosen', 1), ('other', 2)],
      );
    });

    test('ahead of old unplaced notes, which stay newest first', () {
      final added = addNoteFirst([
        _note('old', 1),
        _note('newer', 2),
      ], _note('new', 5));
      expect(added.note.sortOrder, 0);
      expect(
        [for (final n in added.placed) (n.text, n.sortOrder)],
        [('newer', 1), ('old', 2)],
      );
    });

    test('the first note of an exercise is placed first', () {
      final added = addNoteFirst(const [], _note('only', 1));
      expect(added.placed, isEmpty);
      expect(added.note.sortOrder, 0);
    });
  });

  test('the place travels in a backup', () {
    final note = _note('a', 1, order: 3);
    expect(ExerciseNote.fromJson(note.toJson()).sortOrder, 3);
    expect(_note('b', 1).toJson().containsKey('order'), isFalse);
  });
}
