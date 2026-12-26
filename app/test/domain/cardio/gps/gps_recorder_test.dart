import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/gps/gps_profile.dart';
import 'package:soretoday/domain/cardio/gps/gps_recorder.dart';

import 'gps_fixtures.dart';

GpsRecorder _record(
  FixTrail trail, {
  CardioModality modality = CardioModality.outdoorRun,
  bool autoPause = false,
}) {
  final recorder = GpsRecorder(GpsProfile.of(modality), autoPause: autoPause)
    ..start(t0);
  for (final fix in trail.fixes) {
    recorder
      ..tick(fix.time)
      ..add(fix);
  }
  return recorder;
}

void main() {
  test('a straight kilometre with noisy fixes measures a kilometre', () {
    final trail = FixTrail(noise: 4)..leg(1000, speed: 3);
    final recorder = _record(trail);
    expect(recorder.meters, closeTo(1000, 20));
    expect(recorder.movingSeconds(trail.time), closeTo(333, 1));
    expect(recorder.route.sections, hasLength(1));
  });

  test('a square loop keeps its corners', () {
    final trail = FixTrail(noise: 3)
      ..leg(250, bearing: 0)
      ..leg(250, bearing: 90)
      ..leg(250, bearing: 180)
      ..leg(250, bearing: 270);
    expect(_record(trail).meters, closeTo(1000, 30));
  });

  test('standing still adds no distance', () {
    final trail = FixTrail(noise: 5, accuracy: 8)..stand(180);
    expect(_record(trail).meters, lessThan(10));
  });

  test('a ride every two seconds measures right', () {
    final trail = FixTrail(noise: 4)..leg(5000, speed: 8, every: 2);
    final recorder = _record(trail, modality: CardioModality.outdoorCycle);
    expect(recorder.meters, closeTo(5000, 75));
  });

  test('a lone spike is dropped', () {
    final trail = FixTrail(noise: 2)
      ..leg(300)
      ..spike(150)
      ..leg(300);
    final recorder = _record(trail);
    expect(recorder.meters, closeTo(600, 15));
    expect(recorder.route.sections, hasLength(1));
  });

  test('a fix believed after three jumps starts a new section', () {
    final trail = FixTrail(noise: 0)
      ..leg(100)
      ..lose(1, meters: 200)
      ..leg(100);
    final recorder = _record(trail);
    expect(recorder.route.sections, hasLength(2));
    // The jump itself is not counted.
    expect(recorder.meters, lessThan(220));
  });

  group('lost signal', () {
    test('moving through it: counted in a straight line, drawn as a gap', () {
      final trail = FixTrail(noise: 2)
        ..leg(500)
        ..lose(60, meters: 180)
        ..leg(500);
      final recorder = _record(trail, autoPause: true);
      expect(recorder.route.sections, hasLength(2));
      expect(recorder.meters, closeTo(1180, 25));
      // The minute in the tunnel is moving time.
      expect(recorder.movingSeconds(trail.time), closeTo(393, 10));
    });

    test('standing through it with auto-pause: not moving time', () {
      final trail = FixTrail(noise: 2)
        ..leg(300)
        ..lose(120)
        ..leg(300);
      final recorder = _record(trail, autoPause: true);
      expect(recorder.meters, closeTo(600, 15));
      expect(recorder.movingSeconds(trail.time), closeTo(200, 12));
    });
  });

  group('auto-pause', () {
    test('a stop at a crossing leaves the moving time out', () {
      final trail = FixTrail(noise: 2)
        ..leg(300)
        ..stand(40)
        ..leg(300);
      final recorder = _record(trail, autoPause: true);
      expect(recorder.meters, closeTo(600, 20));
      expect(recorder.movingSeconds(trail.time), closeTo(200, 10));
      expect(recorder.status, GpsStatus.recording);
    });

    test('pauses while standing, and only with auto-pause on', () {
      final trail = FixTrail(noise: 2)
        ..leg(300)
        ..stand(30);
      expect(_record(trail, autoPause: true).status, GpsStatus.autoPaused);
      final off = _record(trail);
      expect(off.status, GpsStatus.recording);
      expect(off.movingSeconds(trail.time), closeTo(130, 1));
    });

    test('a slow walk is not a stop', () {
      final trail = FixTrail(noise: 2)..leg(300, speed: 1);
      final recorder = _record(
        trail,
        modality: CardioModality.walk,
        autoPause: true,
      );
      expect(recorder.status, GpsStatus.recording);
      expect(recorder.movingSeconds(trail.time), closeTo(300, 12));
    });
  });

  test('a pause by hand counts nothing and leaves a gap', () {
    final trail = FixTrail(noise: 0)..leg(300);
    final recorder = _record(trail);
    recorder.pause(trail.time);
    final walked = FixTrail(noise: 0)
      ..time = trail.time
      ..leg(300);
    for (final fix in walked.fixes.take(60)) {
      recorder.add(fix);
    }
    recorder.resume(walked.fixes[60].time);
    for (final fix in walked.fixes.skip(60)) {
      recorder.add(fix);
    }
    expect(recorder.route.sections, hasLength(2));
    // The smoother trails a few metres behind at each end of a section.
    expect(recorder.meters, closeTo(300 + 39 * 3, 15));
    expect(recorder.movingSeconds(walked.time), closeTo(140, 2));
  });

  test('speed and climb', () {
    final trail = FixTrail(noise: 2)
      ..leg(600, speed: 2.5, climb: 40, altitudeNoise: 2);
    final recorder = _record(trail, modality: CardioModality.hike);
    expect(recorder.currentSpeed(), closeTo(2.5, 0.4));
    expect(recorder.averageSpeed(trail.time), closeTo(2.5, 0.1));
    expect(recorder.climb, closeTo(40, 6));
    expect(recorder.hasSignal(trail.time), isTrue);
    expect(
      recorder.hasSignal(trail.time.add(const Duration(minutes: 1))),
      isFalse,
    );
  });
}
