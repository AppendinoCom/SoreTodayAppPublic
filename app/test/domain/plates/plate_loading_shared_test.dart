import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/plates/plate_loading.dart';

import '../../support/shared_sheets.dart';

/// The cases the web and the API read too (`fixtures/plate-loading.json`).
void main() {
  final shared = sharedFixture('plate-loading');

  group('the plates of a weight', () {
    for (final c in casesOf(shared, 'loads')) {
      test(c['name']! as String, () {
        final loading = PlateLoading(
          barWeight: c['bar']! as num,
          plates: (c['plates']! as List<Object?>).cast<num>(),
          sides: c['sides']! as int,
        );
        final weight = c['weight']! as num;
        final loaded = loading.atOrBelow(weight);
        expect(loaded, c['atOrBelow']);
        expect(loading.atOrAbove(weight), c['atOrAbove']);
        expect([
          if (loaded != null)
            for (final plate in loading.platesFor(loaded))
              [plate.plate, plate.count],
        ], c['side']);
      });
    }
  });

  group('what the plates of an exercise go on', () {
    for (final c in casesOf(shared, 'bars')) {
      final name = c['exercise']! as String;
      test(name, () {
        final equipment = (c['equipment']! as List<Object?>).cast<String>();
        expect(detectBarKind(name, equipment: equipment)?.name, c['bar']);
      });
    }
  });
}
