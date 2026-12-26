import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/block_steps.dart';

void main() {
  int up(int s) => stepDuration(s, up: true);
  int down(int s) => stepDuration(s, up: false);

  test('5 s under a minute, 15 s under 5 minutes, then a minute', () {
    expect(up(30), 35);
    expect(up(55), 60);
    expect(up(60), 75);
    expect(up(285), 300);
    expect(up(300), 360);
    expect(up(1800), 1860);
  });

  test('down lands on the boundary first', () {
    expect(down(60), 55);
    expect(down(75), 60);
    expect(down(300), 285);
    expect(down(360), 300);
  });

  test('an odd time snaps onto the grid', () {
    expect(up(62), 75);
    expect(down(62), 60);
    expect(up(1830), 1860);
    expect(down(1830), 1800);
  });

  test('never under 5 s', () {
    expect(down(5), 5);
    expect(down(10), 5);
  });

  test('distance: 0.1 under 1, 0.25 under 5, then 0.5', () {
    expect(stepDistance(0.5, up: true), 0.6);
    expect(stepDistance(1, up: true), 1.25);
    expect(stepDistance(1, up: false), 0.9);
    expect(stepDistance(5, up: true), 5.5);
    expect(stepDistance(5, up: false), 4.75);
    expect(stepDistance(0.1, up: false), 0.1);
  });

  test('rounds stay between 2 and 50', () {
    expect(stepRounds(2, up: false), 2);
    expect(stepRounds(7, up: true), 8);
    expect(stepRounds(50, up: true), 50);
  });
}
