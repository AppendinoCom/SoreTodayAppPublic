import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/launch/launch_logic.dart';

void main() {
  LaunchFrame at(int ms) => launchFrameAt(Duration(milliseconds: ms));

  test('starts with the kettlebell above the screen and no flame', () {
    final f = at(0);
    expect(f.drop, 1);
    expect(f.flameRise, 0);
    expect(f.sparks, isNull);
    expect(f.opacity, 1);
  });

  test('the kettlebell lands at impact, squashed, and sparks fly', () {
    final f = at(LaunchTimes.impact.inMilliseconds);
    expect(f.drop, 0);
    expect(f.tilt, closeTo(0, 1e-9));
    expect(f.squash, greaterThan(0.1));
    expect(f.sparks, 0);
  });

  test('the flame grows warm and flickering', () {
    final f = at(900);
    expect(f.flameRise, inInclusiveRange(0.3, 1.2));
    expect(f.flicker, greaterThan(0.3));
    expect(f.heat, greaterThan(0.3));
  });

  test('settles into the resting mark before the fade', () {
    final f = at(LaunchTimes.fadeStart.inMilliseconds);
    const rest = LaunchFrame.rest;
    expect(f.drop, rest.drop);
    expect(f.tilt, closeTo(rest.tilt, 1e-9));
    expect(f.squash, rest.squash);
    expect(f.flameRise, closeTo(rest.flameRise, 1e-9));
    expect(f.flicker, rest.flicker);
    expect(f.heat, rest.heat);
    expect(f.sparks, isNull);
    expect(f.opacity, 1);
  });

  test('fades out by the end', () {
    expect(at(LaunchTimes.total.inMilliseconds).opacity, 0);
    expect(at(1950).opacity, inExclusiveRange(0, 1));
  });
}
