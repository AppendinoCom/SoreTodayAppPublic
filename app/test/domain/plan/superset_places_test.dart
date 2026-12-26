import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/superset_places.dart';

Routine _day(Map<String, String?> groups) => Routine(
  id: 'd',
  name: 'Day',
  slots: [
    for (final MapEntry(key: id, value: group) in groups.entries)
      Slot(id: id, exerciseId: id, supersetGroup: group),
  ],
);

void main() {
  test('supersets are lettered as they come, their exercises counted', () {
    final day = _day({
      'squat': null,
      'curl': 'arms',
      'pushdown': 'arms',
      'fly': 'A',
      'row': 'A',
      'crunch': 'A',
    });
    expect(supersetPlaces(day), {
      'curl': 'A1',
      'pushdown': 'A2',
      'fly': 'B1',
      'row': 'B2',
      'crunch': 'B3',
    });
  });

  test('one left without its partners is on its own', () {
    expect(supersetPlaces(_day({'curl': 'A', 'fly': 'B', 'row': 'B'})), {
      'fly': 'A1',
      'row': 'A2',
    });
    expect(supersetPlaces(_day({'squat': null})), isEmpty);
  });
}
