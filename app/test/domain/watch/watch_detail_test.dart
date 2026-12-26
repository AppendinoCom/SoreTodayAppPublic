import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/watch/watch_detail.dart';

Slot _slot(
  List<Map<String, Object?>> sets, {
  List<Object?> warmups = const [],
}) => Slot.fromJson({
  'id': 's',
  'exercise': 'x',
  'warmups': warmups,
  'sets': sets,
});

void main() {
  test('one rep range and one RIR: 3 × 8–10 · RIR 2, warm-ups left out', () {
    final plan = watchPlanOf(
      _slot(
        [
          for (var i = 0; i < 3; i++) {'reps': '8-10', 'rir': 2},
        ],
        warmups: [
          {'reps': '5', 'rir': 5},
        ],
      ),
    );
    expect(plan?.toJson(), {'sets': 3, 'repsMin': 8, 'repsMax': 10, 'rir': 2});
  });

  test('RIR only where the plan sets it', () {
    final plan = watchPlanOf(
      _slot([
        {'reps': '6'},
        {'reps': '6'},
      ]),
    );
    expect(plan?.toJson(), {'sets': 2, 'repsMin': 6, 'repsMax': 6});
  });

  test('a count the plan names in words', () {
    expect(
      watchPlanOf(
        _slot([
          {'reps': 'AMRAP'},
        ]),
      )?.toJson(),
      {'sets': 1, 'repsText': 'AMRAP'},
    );
  });

  test('no plan, no line', () {
    expect(watchPlanOf(null), isNull);
    expect(watchPlanOf(_slot(const [])), isNull);
  });
}
