import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_finisher.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';

void main() {
  test('fresh legs and a fitness goal: a short HIIT finisher', () {
    final s = cardioFinisher(
      available: availableModalities({'air-bike', 'treadmill'}),
    );
    expect(s.type, CardioSessionType.hiit);
    expect(s.modality, CardioModality.airBike);
    expect(s.minutes, inInclusiveRange(8, 12));
    expect(s.segments.first.kind, SegmentKind.work);
    expect(s.segments.last.kind, SegmentKind.cooldown);
  });

  test('lifting first or tired legs: zone 2 on the gentlest machine', () {
    final gym = availableModalities({'rowing-machine', 'treadmill', 'ski-erg'});
    for (final s in [
      cardioFinisher(available: gym, goal: CardioGoal.buildMuscle, minutes: 15),
      cardioFinisher(available: gym, legFreshness: 0.3, minutes: 15),
    ]) {
      expect(s.type, CardioSessionType.easy);
      expect(s.segments.single.target.zone, 2);
      expect(s.minutes, 15);
      expect(s.modality, CardioModality.skiErg);
    }
  });

  test('minutes are kept within 10 to 20 for zone 2', () {
    final s = cardioFinisher(
      available: const {CardioModality.bike},
      goal: CardioGoal.getStronger,
      minutes: 60,
    );
    expect(s.minutes, 20);
    expect(s.modality, CardioModality.bike);
  });
}
