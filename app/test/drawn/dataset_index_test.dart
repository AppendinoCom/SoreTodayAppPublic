import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/library_link.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/drawn/dataset_index.dart';

const _revision = '0123456789abcdef0123456789abcdef01234567';
const _folder =
    'https://cdn.jsdelivr.net/gh/hasaneyldrm/exercises-dataset@$_revision';

DatasetIndex _index(Object? files) =>
    DatasetIndex.fromJson({'revision': _revision, 'files': files});

void main() {
  final index = _index({'0294': '0294-abc'});

  test('a library exercise and one paired with it have its pictures', () {
    const curl = Exercise(id: 'lib.0294', name: 'Curl', libraryId: '0294');
    final picture = index.pictureOf(curl)!;
    expect(picture.still, '$_folder/images/0294-abc.jpg');
    expect(picture.animation, '$_folder/videos/0294-abc.gif');
  });

  test('one the library does not hold is looked for by its name', () {
    const mine = Exercise(id: 'mine', name: 'My curl');
    LibraryEntry? byName(String name) =>
        name == 'My curl' ? const LibraryEntry(id: '0294', name: 'Curl') : null;
    expect(index.pictureOf(mine, matchName: byName), isNotNull);
    expect(index.pictureOf(mine), isNull);
  });

  test('its own video, or the word of the lifter, stands before them', () {
    const filmed = Exercise(
      id: 'a',
      name: 'Curl',
      libraryId: '0294',
      videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
    );
    const unlinked = Exercise(
      id: 'b',
      name: 'Curl',
      libraryId: unlinkedLibraryId,
    );
    expect(index.pictureOf(filmed), isNull);
    expect(index.pictureOf(unlinked), isNull);
  });

  test('a file that is not an index brings no pictures', () {
    expect(DatasetIndex.fromJson(null).stems, isEmpty);
    expect(DatasetIndex.fromJson({'revision': 'main'}).stems, isEmpty);
    expect(_index(const <Object?>[]).stems, isEmpty);
    expect(_index({'0294': '../x', '0295': 5}).stems, isEmpty);
  });
}
