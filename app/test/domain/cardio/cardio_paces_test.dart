import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';

import 'cardio_fixtures.dart';

CardioEffort _effort(
  num meters,
  int seconds, {
  int ago = 3,
  CardioModality modality = CardioModality.outdoorRun,
}) => CardioEffort(
  modality: modality,
  meters: meters,
  seconds: seconds,
  at: daysAgo(ago),
);

void main() {
  test('a beginner runner gets a 36-minute 5 km', () {
    final paces = pacesFor(CardioModality.outdoorRun, const [], now: monday)!;
    expect(paces.isOwn, isFalse);
    expect(paces.fiveKSeconds, 2160);
  });

  test('a machine without results goes by effort', () {
    expect(pacesFor(CardioModality.rowing, const [], now: monday), isNull);
  });

  test('the best recent effort sets the paces', () {
    final paces = pacesFor(CardioModality.outdoorRun, [
      _effort(5000, 1500),
      _effort(5000, 1800),
      _effort(10000, 3000, ago: 90),
    ], now: monday)!;
    expect(paces.isOwn, isTrue);
    expect(paces.fiveKPace, closeTo(300, 0.01));
    expect(paces.easy.from, greaterThan(paces.tempo.to));
    expect(paces.tempo.from, greaterThan(paces.interval.to - 1));
  });

  test('a longer effort predicts 5 km by Riegel; short ones do not count', () {
    final paces = pacesFor(CardioModality.treadmill, [
      _effort(10000, 3000),
      _effort(400, 60),
    ], now: monday)!;
    // 50:00 for 10 km is about 23:58 for 5 km.
    expect(paces.fiveKSeconds, closeTo(1439, 2));
  });

  test('a rower has paces of its own', () {
    final paces = pacesFor(CardioModality.rowing, [
      _effort(2000, 480, modality: CardioModality.rowing),
      _effort(5000, 1500),
    ], now: monday)!;
    expect(paces.isOwn, isTrue);
    expect(paces.fiveKPace, greaterThan(240));
  });
}
