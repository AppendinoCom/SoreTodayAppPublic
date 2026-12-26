import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plan/update/kept_versions.dart';

void main() {
  test('a version turned down is remembered for its program alone', () {
    final kept = const KeptVersions().keeping('a', '2').keeping('b', '5');
    expect(kept.has('a', '2'), isTrue);
    expect(kept.has('a', '3'), isFalse);
    expect(kept.has('b', '2'), isFalse);
    expect(kept.has('a', null), isFalse);
  });

  test('it reads back what it wrote, and nonsense as no choice', () {
    final kept = const KeptVersions().keeping('a', '2');
    expect(KeptVersions.of(kept.toJson()).has('a', '2'), isTrue);
    expect(KeptVersions.of({'a': 2, 'b': '3'}).toJson(), {'b': '3'});
    expect(KeptVersions.of('x').toJson(), isEmpty);
    expect(KeptVersions.of(null).toJson(), isEmpty);
  });
}
