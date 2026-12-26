import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/routine_folders/routine_shelf.dart';
import 'package:soretoday/domain/routine_folders/shelf_preview.dart';

String _describe(ShelfEntry entry) => switch (entry) {
  ShelfRoutine(:final routineId) => routineId,
  ShelfFolder(:final folder, :final count) => '${folder.name} ($count)',
};

void main() {
  const hotel = RoutineFolder(id: 'f.hotel', name: 'Hotel');
  const empty = RoutineFolder(id: 'f.empty', name: 'Empty');

  test('routines in no folder come first, then each folder as one', () {
    final shelf = RoutineShelf(
      folders: const [hotel, empty],
      routines: const [
        FiledRoutine('h1', 'f.hotel'),
        FiledRoutine('h2', 'f.hotel'),
        FiledRoutine('push', null),
        FiledRoutine('pull', null),
      ],
    );
    final known = {'h1', 'h2', 'push', 'pull'};
    expect(shelfPreview(shelf, known).map(_describe), [
      'push',
      'pull',
      'Hotel (2)',
    ]);
  });

  test('at most four, and only routines that exist', () {
    final shelf = RoutineShelf(
      folders: const [hotel],
      routines: const [
        FiledRoutine('a', null),
        FiledRoutine('b', null),
        FiledRoutine('gone', null),
        FiledRoutine('c', null),
        FiledRoutine('d', null),
        FiledRoutine('h1', 'f.hotel'),
      ],
    );
    expect(shelfPreview(shelf, {'a', 'b', 'c', 'd', 'h1'}).map(_describe), [
      'a',
      'b',
      'c',
      'd',
    ]);
    expect(shelfPreview(shelf, {'h1'}).map(_describe), ['Hotel (1)']);
    expect(shelfPreview(shelf, const {}), isEmpty);
  });
}
