import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/builtin/built_in_program.dart';

BuiltInIndex _index(String collection, Map<String, String?> copyById) =>
    BuiltInIndex.fromJson({
      'programs': [
        for (final MapEntry(key: id, value: copy) in copyById.entries)
          {
            'id': id,
            'name': id,
            'file': '$id.json',
            'daysPerWeek': 3,
            'weeks': 4,
            'publicCopy': ?copy,
          },
      ],
    }, collection: collection);

List<String> _ids(Iterable<BuiltInIndex> indexes) => [
  for (final entry in BuiltInIndex.merged(indexes).entries) entry.id,
];

void main() {
  final open = _index(builtInProgramsDir, {'copy': null, 'other': null});

  test('a plan is there next to its public copy', () {
    final owners = _index('assets/others', {'original': 'copy'});
    expect(_ids([open, owners]), ['copy', 'other', 'original']);
  });

  test('the public plans are there without the originals', () {
    expect(_ids([open]), ['copy', 'other']);
  });
}
