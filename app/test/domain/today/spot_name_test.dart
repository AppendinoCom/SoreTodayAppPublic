import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/today/spot_name.dart';

void main() {
  test('a name that starts with its own day number loses it', () {
    expect(nameAfterDayNumber('Day 2: Upper', 2), 'Upper');
    expect(nameAfterDayNumber('Day 2 - Upper', 2), 'Upper');
    expect(nameAfterDayNumber('Day 2 · Upper', 2), 'Upper');
    expect(nameAfterDayNumber('day 02 – Pull', 2), 'Pull');
    expect(nameAfterDayNumber('D2 Lower', 2), 'Lower');
    expect(nameAfterDayNumber('Day 12: Arms', 12), 'Arms');
  });

  test('a name that is only the day number leaves nothing', () {
    expect(nameAfterDayNumber('Day 2', 2), '');
  });

  test('other names stay as they are', () {
    expect(nameAfterDayNumber('Upper A', 2), 'Upper A');
    expect(nameAfterDayNumber('Day 3: Legs', 2), 'Day 3: Legs');
    expect(nameAfterDayNumber('Daytime cardio', 2), 'Daytime cardio');
    expect(nameAfterDayNumber('Deadlift day', 2), 'Deadlift day');
    expect(nameAfterDayNumber('Day 21: Arms', 2), 'Day 21: Arms');
  });
}
