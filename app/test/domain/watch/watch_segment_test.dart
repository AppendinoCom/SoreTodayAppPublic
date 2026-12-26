import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/watch/watch_cardio.dart';

void main() {
  List<Map<String, Object?>> segmentsOf(GuidedIntent intent, int minutes) => [
    for (final segment in buildGuidedSession(
      intent,
      CardioModality.bike,
      minutes: minutes,
    ).segments)
      WatchSegment.of(segment.target).toJson(),
  ];

  test('a guided segment sends its span and what it is for', () {
    final endurance = segmentsOf(GuidedIntent.endurance, 30);
    expect(endurance[1], {
      'kind': 'steady',
      'zone': 2,
      'zoneTo': 3,
      'guide': 'endurance',
    });
    expect(endurance.first['zoneTo'], 2, reason: 'warm-up spans zones 1–2');
    expect(endurance.first['zone'], 1);
  });

  test('a single-zone target sends no zoneTo', () {
    final steady = segmentsOf(GuidedIntent.fatBurn, 15)[1];
    expect(steady, {'kind': 'steady', 'zone': 2, 'guide': 'fatBurn'});
  });
}
