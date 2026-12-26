import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/activity_choice.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';

List<CardioModality> _of(List<ActivityOption> options, ActivityGroup group) => [
  for (final option in options)
    if (option.group == group) option.modality,
];

void main() {
  test('the gym equipment comes first, then no equipment, then the rest', () {
    final options = activityOptions({GymItem.treadmill, GymItem.rowingMachine});
    expect(_of(options, ActivityGroup.atGym), [
      CardioModality.treadmill,
      CardioModality.rowing,
    ]);
    expect(_of(options, ActivityGroup.noEquipment), [
      CardioModality.outdoorRun,
      CardioModality.walk,
      CardioModality.outdoorCycle,
      CardioModality.hike,
      CardioModality.other,
    ]);
    expect(
      _of(options, ActivityGroup.elsewhere),
      contains(CardioModality.bike),
    );
    expect(
      options.map((o) => o.group).toList(),
      [...options.map((o) => o.group)]..sort((a, b) => a.index - b.index),
    );
  });

  test('offers every activity of the catalogue once', () {
    final options = activityOptions(const {});
    expect(
      options.map((o) => o.modality).toSet(),
      CardioModality.values.toSet(),
    );
    expect(options, hasLength(CardioModality.values.length));
    expect(_of(options, ActivityGroup.atGym), isEmpty);
  });

  test('without a gym every machine counts as there', () {
    final options = activityOptions(null);
    expect(_of(options, ActivityGroup.elsewhere), isEmpty);
    expect(_of(options, ActivityGroup.atGym), contains(CardioModality.skiErg));
  });

  test('recent activities lead their group', () {
    final options = activityOptions(
      {GymItem.treadmill, GymItem.rowingMachine},
      recent: [CardioModality.hike, CardioModality.rowing],
    );
    expect(_of(options, ActivityGroup.atGym).first, CardioModality.rowing);
    expect(_of(options, ActivityGroup.noEquipment).first, CardioModality.hike);
  });
}
