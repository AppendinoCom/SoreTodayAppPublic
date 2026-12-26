import 'package:flutter/painting.dart';

import 'glyph_pen.dart';

/// Cardio machines of the gym catalogue, by icon key, seen from the side
/// with the front on the right.
const cardioGlyphs = <String, GlyphDrawing>{
  'treadmill': _treadmill,
  'rower': _rower,
  'bike': _bike,
  'recumbent-bike': _recumbentBike,
  'spin-bike': _spinBike,
  'air-bike': _airBike,
  'elliptical': _elliptical,
  'stair-climber': _stairClimber,
  'ski-erg': _skiErg,
  'arm-ergometer': _armErgometer,
  'jump-rope': _jumpRope,
  'pool': _pool,
};

void _treadmill(GlyphPen p) {
  p
    ..box(2.4, 17.4, 21.6, 20.4, 1.5)
    ..line(19.6, 17.4, 17.4, 6.4)
    ..pad(14.6, 5, 20.4, 3.8, 2.6)
    ..line(17.8, 9.4, 13.4, 9.4)
    ..head(8.6, 4.4)
    ..line(8.2, 6.8, 7.6, 11.4)
    ..polyline([8, 8.4, 10.6, 10.4])
    ..polyline([7.6, 11.4, 10, 13.6, 9.4, 16.4])
    ..polyline([7.6, 11.4, 5.6, 14, 3.6, 14.2]);
}

void _rower(GlyphPen p) {
  // Seated on the rail, legs bent, pulling the chain from the flywheel.
  p
    ..line(2, 19.4, 16.6, 19.4)
    ..line(3.4, 19.4, 3.4, 21)
    ..circle(19, 16.2, 3.2)
    ..dot(19, 16.2, 0.9)
    ..line(16.6, 19.4, 17.4, 21)
    ..head(6.4, 6.6)
    ..line(6.6, 9, 7.4, 15.6)
    ..polyline([7.4, 15.6, 11.4, 11.4, 14.4, 17])
    ..polyline([6.8, 10.6, 10.4, 13, 13.6, 12.4])
    ..line(13.6, 12.4, 16.6, 14.4)
    ..pad(5.6, 17.4, 9.4, 17.4, 2.4);
}

void _bike(GlyphPen p) {
  // An upright bike: covered flywheel, saddle behind, bars in front.
  p
    ..line(5, 7.4, 9.4, 7.4)
    ..line(7.6, 7.4, 9.2, 13.4)
    ..box(7.2, 12.2, 18.2, 18, 3)
    ..line(15.4, 12.2, 17.8, 5.4)
    ..line(15.8, 4.8, 20.2, 4.8)
    ..circle(11.4, 15.1, 1.2)
    ..line(4.2, 20.8, 19.8, 20.8)
    ..line(9, 18, 8, 20.8)
    ..line(16.4, 18, 17.4, 20.8);
}

void _recumbentBike(GlyphPen p) {
  // A low seat with a back rest, pedals out in front.
  p
    ..pad(3.6, 6.6, 5.6, 14.2, 2.8)
    ..pad(5.8, 15.8, 11, 15.8, 2.8)
    ..line(8.4, 17.2, 8.4, 20.6)
    ..line(8.4, 19, 17.4, 15.6)
    ..circle(18.4, 15, 2.6)
    ..line(18.4, 12.4, 19.8, 6.6)
    ..line(18.4, 6.4, 21.4, 6.4)
    ..line(2.6, 20.6, 21.4, 20.6);
}

void _spinBike(GlyphPen p) {
  // An open flywheel in front, a saddle high at the back.
  p
    ..line(3, 20.6, 21.4, 20.6)
    ..circle(17, 15.4, 3.6)
    ..dot(17, 15.4, 0.9)
    ..polyline([5.2, 20.6, 9.2, 13.4, 17, 15.4])
    ..line(9.2, 13.4, 7.4, 6.8)
    ..line(5.2, 6.4, 9.6, 6.4)
    ..line(9.2, 13.4, 15.4, 6.8)
    ..polyline([15.4, 6.8, 18.6, 5.6, 20.2, 7.4])
    ..line(19, 19, 20.4, 20.6);
}

void _airBike(GlyphPen p) {
  // A big fan wheel in front and handles that swing with the pedals.
  p
    ..circle(16, 13.4, 5.6)
    ..line(16, 7.8, 16, 19)
    ..line(11.2, 10.6, 20.8, 16.2)
    ..line(11.2, 16.2, 20.8, 10.6)
    ..line(16, 13.4, 13.6, 3)
    ..line(12, 3, 15, 3)
    ..line(4.6, 7.4, 9, 7.4)
    ..polyline([6.8, 7.4, 8.4, 14.4, 11, 13.6])
    ..line(3.4, 20.6, 21.4, 20.6)
    ..line(8.4, 14.4, 6.4, 20.6);
}

void _elliptical(GlyphPen p) {
  // Pedals on long arms, handles that swing, the drive in front.
  p
    ..line(2.4, 20.6, 21.6, 20.6)
    ..circle(18.4, 16.8, 2.8)
    ..line(18.4, 14, 18.4, 7.2)
    ..pad(16.8, 5.8, 21, 5.8, 2.4)
    ..line(5.4, 17.6, 16, 15.4)
    ..pad(3.4, 17.8, 8, 17.8, 2.4)
    ..line(16, 15.4, 13.4, 3.4)
    ..line(12, 3.4, 14.8, 3.4)
    ..line(18.4, 13, 14.8, 9.6);
}

void _stairClimber(GlyphPen p) {
  // Moving stairs rising to the console, a handrail beside them.
  p
    ..polyline([
      2.4,
      20.6,
      5.4,
      20.6,
      5.4,
      17,
      9,
      17,
      9,
      13.4,
      12.6,
      13.4,
      12.6,
      9.8,
      16.2,
      9.8,
    ])
    ..line(16.2, 9.8, 16.2, 20.6)
    ..line(5.4, 20.6, 21.6, 20.6)
    ..line(19.6, 20.6, 19.6, 6.4)
    ..pad(17.6, 4.8, 21.6, 4.8, 2.4)
    ..line(19.6, 9, 8.4, 6.6)
    ..line(8.4, 6.6, 8.4, 8.6);
}

void _skiErg(GlyphPen p) {
  // A tall column with its fan on top and two handles on cords.
  p
    ..box(9.6, 2.6, 14.4, 17.6, 1.6)
    ..circle(12, 6.4, 1.6)
    ..line(9.6, 5, 6.2, 11)
    ..line(14.4, 5, 17.8, 11)
    ..line(5.4, 11, 5.4, 14.6)
    ..line(18.6, 11, 18.6, 14.6)
    ..pad(4.6, 19.4, 19.4, 19.4, 2.4);
}

void _armErgometer(GlyphPen p) {
  // A crank at chest height on a pedestal.
  p
    ..circle(12, 8.4, 3)
    ..line(14.2, 6.4, 17.6, 3.4)
    ..line(17.6, 1.8, 17.6, 5)
    ..line(9.8, 10.4, 6.4, 13.4)
    ..line(6.4, 11.8, 6.4, 15)
    ..line(12, 11.4, 12, 20.6)
    ..line(6.4, 20.6, 17.6, 20.6);
}

void _jumpRope(GlyphPen p) {
  p
    ..path(
      Path()
        ..moveTo(5, 14.4)
        ..cubicTo(5, -0.4, 19, -0.4, 19, 14.4),
    )
    ..pad(5, 15.6, 5, 20.4, 2.8)
    ..pad(19, 15.6, 19, 20.4, 2.8);
}

/// A pool ladder over the edge, with the water's waves below.
void _pool(GlyphPen p) {
  Path wave(double y) => Path()
    ..moveTo(3, y)
    ..cubicTo(5, y - 1.6, 7, y - 1.6, 9, y)
    ..cubicTo(11, y + 1.6, 13, y + 1.6, 15, y)
    ..cubicTo(17, y - 1.6, 19, y - 1.6, 21, y);
  p
    ..path(
      Path()
        ..moveTo(8, 13)
        ..lineTo(8, 5.6)
        ..cubicTo(8, 3.4, 11, 3.4, 11, 5.6),
    )
    ..path(
      Path()
        ..moveTo(14, 13)
        ..lineTo(14, 5.6)
        ..cubicTo(14, 3.4, 17, 3.4, 17, 5.6),
    )
    ..line(8, 8, 14, 8)
    ..line(8, 11, 14, 11)
    ..path(wave(16))
    ..path(wave(20));
}
