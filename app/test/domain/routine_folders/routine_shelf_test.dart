import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/routine_folders/routine_shelf.dart';
import 'package:soretoday/domain/routine_folders/shelf_rows.dart';

const _push = RoutineFolder(id: 'push', name: 'Push');
const _pull = RoutineFolder(id: 'pull', name: 'Pull');

RoutineShelf _shelf() => RoutineShelf(
  folders: [_push, _pull],
  routines: const [
    FiledRoutine('bench', 'push'),
    FiledRoutine('rows', 'pull'),
    FiledRoutine('ohp', 'push'),
    FiledRoutine('legs', null),
    FiledRoutine('chins', 'pull'),
  ],
);

List<String> _keys(List<ShelfRow> rows) => [for (final row in rows) row.key];

void main() {
  test('routines stand folder by folder, then the unfiled ones', () {
    final shelf = _shelf();
    expect(shelf.routinesIn('push'), ['bench', 'ohp']);
    expect(shelf.routinesIn('pull'), ['rows', 'chins']);
    expect(shelf.routinesIn(null), ['legs']);
    expect(shelf.folderOf('rows'), 'pull');
  });

  test('a routine in a folder that is not there counts as unfiled', () {
    final shelf = RoutineShelf(
      folders: const [_push],
      routines: const [FiledRoutine('rows', 'gone'), FiledRoutine('a', 'push')],
    );
    expect(shelf.routinesIn(null), ['rows']);
    expect(shelf.folderOf('rows'), isNull);
    expect(shelf.folderNames, {'a': 'Push'});
  });

  test('every filed routine has the name of its folder', () {
    expect(_shelf().folderNames, {
      'bench': 'Push',
      'ohp': 'Push',
      'rows': 'Pull',
      'chins': 'Pull',
    });
  });

  test('rows: headings, routines, collapsed folders and the unfiled', () {
    final rows = shelfRows(_shelf(), {'pull'});
    expect(_keys(rows), [
      'folder:push',
      'routine:bench',
      'routine:ohp',
      'folder:pull',
      'unfiled',
      'routine:legs',
    ]);
    final pull = rows[3] as FolderRow;
    expect(pull.count, 2);
    expect(pull.collapsed, isTrue);
  });

  test('without folders the rows are just the routines', () {
    final shelf = RoutineShelf(
      folders: const [],
      routines: const [FiledRoutine('a', null), FiledRoutine('b', null)],
    );
    expect(_keys(shelfRows(shelf, const {})), ['routine:a', 'routine:b']);
    final moved = moveShelfRow(shelf, shelfRows(shelf, const {}), 1, 0);
    expect(moved.routinesIn(null), ['b', 'a']);
  });

  group('dragging', () {
    test('a routine into another folder', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, const {});
      // bench (1) dropped after rows (index 4 once bench is out).
      final moved = moveShelfRow(shelf, rows, 1, 4);
      expect(moved.routinesIn('push'), ['ohp']);
      expect(moved.routinesIn('pull'), ['rows', 'bench', 'chins']);
    });

    test('a routine out of every folder, under the unfiled heading', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, const {});
      final moved = moveShelfRow(shelf, rows, 1, rows.length - 1);
      expect(moved.folderOf('bench'), isNull);
      expect(moved.routinesIn(null), ['legs', 'bench']);
    });

    test('a routine above the first heading joins the first folder', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, const {});
      final legs = _keys(rows).indexOf('routine:legs');
      final moved = moveShelfRow(shelf, rows, legs, 0);
      expect(moved.routinesIn('push'), ['legs', 'bench', 'ohp']);
    });

    test('a routine under a collapsed folder goes first into it and '
        'the hidden ones stay', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, {'pull'});
      final legs = _keys(rows).indexOf('routine:legs');
      final pull = _keys(rows).indexOf('folder:pull');
      final moved = moveShelfRow(shelf, rows, legs, pull + 1);
      expect(moved.routinesIn('pull'), ['legs', 'rows', 'chins']);
      expect(moved.routinesIn(null), isEmpty);
    });

    test('a folder takes its routines along', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, {'pull'});
      final pull = _keys(rows).indexOf('folder:pull');
      final moved = moveShelfRow(shelf, rows, pull, 0);
      expect([for (final f in moved.folders) f.id], ['pull', 'push']);
      expect(moved.routinesIn('pull'), ['rows', 'chins']);
      expect(moved.routines.first.routineId, 'rows');
    });

    test('the unfiled heading does not move', () {
      final shelf = _shelf();
      final rows = shelfRows(shelf, const {});
      final unfiled = _keys(rows).indexOf('unfiled');
      expect(moveShelfRow(shelf, rows, unfiled, 0), shelf);
    });
  });

  test('moving to a folder puts the routine at its end', () {
    final moved = _shelf().moveToFolder('legs', 'push');
    expect(moved.routinesIn('push'), ['bench', 'ohp', 'legs']);
    expect(_shelf().moveToFolder('nope', 'push'), _shelf());
  });

  test('deleting a folder keeps its routines, unfiled', () {
    final shelf = _shelf().withoutFolder('push');
    expect([for (final f in shelf.folders) f.id], ['pull']);
    expect(shelf.routinesIn(null), ['legs', 'bench', 'ohp']);
  });
}
