import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'glyph_pen.dart';

/// Bands, suspension and accessories of the gym catalogue, by icon key.
/// The resistance band, ab wheel, balls and foam roller keep their coarse
/// drawings.
const accessoryGlyphs = <String, GlyphDrawing>{
  'loop-band': _loopBand,
  'pull-up-band': _pullUpBand,
  'suspension': _suspension,
  'rings': _rings,
  'mat': _mat,
  'sled': _sled,
  'battle-ropes': _battleRopes,
  'climbing-rope': _climbingRope,
  'strap': _strap,
  'parallettes': _parallettes,
  'hand-gripper': _handGripper,
  'wrist-roller': _wristRoller,
  'tire': _tire,
  'sledgehammer': _sledgehammer,
};

void _loopBand(GlyphPen p) {
  p
    ..oval(2.6, 6.4, 21.4, 17.6)
    ..oval(5.6, 9.2, 18.4, 14.8);
}

void _pullUpBand(GlyphPen p) {
  // A long band looped over a bar.
  p
    ..line(2.4, 5, 21.6, 5)
    ..box(9.4, 3.2, 14.6, 21, 2.6);
}

void _suspension(GlyphPen p) {
  p
    ..circle(12, 3, 1.4)
    ..line(12, 4.4, 12, 8.6)
    ..line(12, 8.6, 7, 17.4)
    ..line(12, 8.6, 17, 17.4)
    ..pad(4.6, 18.6, 9, 18.6, 2.6)
    ..pad(15, 18.6, 19.4, 18.6, 2.6);
}

void _rings(GlyphPen p) {
  p
    ..line(2.4, 2.4, 21.6, 2.4)
    ..line(6.8, 2.4, 6.8, 11.2)
    ..line(17.2, 2.4, 17.2, 11.2)
    ..circle(6.8, 15, 3.8)
    ..circle(17.2, 15, 3.8);
}

void _mat(GlyphPen p) {
  // A mat partly rolled out.
  p
    ..circle(6.8, 14.2, 4.6)
    ..arc(6.8, 14.2, 2, 0, 300)
    ..line(6.8, 18.8, 21.6, 18.8)
    ..line(11.4, 14.2, 21.6, 14.2)
    ..line(21.6, 14.2, 21.6, 18.8);
}

void _sled(GlyphPen p) {
  // Two upright poles on a skid, plates stacked on the horn.
  p
    ..polyline([2.4, 20.6, 18.6, 20.6, 21.4, 17.4])
    ..line(5, 20.6, 3.4, 4.4)
    ..line(8.6, 20.6, 7, 4.4)
    ..line(2, 4.4, 8.4, 4.4)
    ..line(8.6, 17.6, 19, 17.6)
    ..line(14.4, 17.6, 14.4, 7.6)
    ..box(10.6, 13.6, 18.2, 15.8, 0.8)
    ..box(10.6, 10.2, 18.2, 12.4, 0.8);
}

void _battleRopes(GlyphPen p) {
  // Two waves running to an anchor on the floor.
  Path wave(double y) => Path()
    ..moveTo(2.4, y)
    ..cubicTo(5.4, y - 5, 8.4, y + 5, 11.4, y)
    ..cubicTo(14, y - 4, 16, y + 3, 18.4, 13.6);
  p
    ..path(wave(8))
    ..path(wave(18))
    ..circle(20, 13.6, 1.6)
    ..line(20, 15.2, 20, 20.6)
    ..line(17.6, 20.6, 22.4, 20.6);
}

void _climbingRope(GlyphPen p) {
  p
    ..line(4, 2.4, 20, 2.4)
    ..line(10.4, 2.4, 10.4, 18)
    ..line(13.6, 2.4, 13.6, 18)
    ..line(10.4, 5, 13.6, 7.4)
    ..line(10.4, 9, 13.6, 11.4)
    ..line(10.4, 13, 13.6, 15.4)
    ..polyline([10.4, 18, 9.4, 21.4])
    ..polyline([12, 18, 12, 21.6])
    ..polyline([13.6, 18, 14.6, 21.4]);
}

void _strap(GlyphPen p) {
  // A stretching strap with a row of loops.
  p
    ..box(7, 2.4, 17, 8, 2.6)
    ..box(7, 9.2, 17, 14.8, 2.6)
    ..box(7, 16, 17, 21.6, 2.6);
}

void _parallettes(GlyphPen p) {
  for (final x in [1.8, 13.2]) {
    p
      ..line(x + 1.4, 9.6, x + 7.6, 9.6)
      ..line(x + 2.4, 9.6, x + 0.6, 17.6)
      ..line(x + 6.6, 9.6, x + 8.4, 17.6)
      ..line(x, 17.6, x + 9, 17.6);
  }
}

void _handGripper(GlyphPen p) {
  // Two handles joined by a coil spring.
  p
    ..circle(12, 4.6, 2.4)
    ..line(10.4, 6.4, 9.4, 9)
    ..line(13.6, 6.4, 14.6, 9)
    ..pad(9, 10.6, 6.6, 20.4, 3)
    ..pad(15, 10.6, 17.4, 20.4, 3);
}

void _wristRoller(GlyphPen p) {
  // A roller with a cord down to a plate.
  p
    ..pad(3, 5, 21, 5, 3.2)
    ..line(12, 6.6, 12, 13.6)
    ..circle(12, 17.4, 3.8)
    ..dot(12, 17.4, 0.9);
}

void _tire(GlyphPen p) {
  // A tyre lying flat, ready to flip.
  p
    ..oval(2.4, 5.4, 21.6, 15)
    ..oval(7.6, 8.2, 16.4, 12.2)
    ..line(2.4, 10.2, 2.4, 14)
    ..line(21.6, 10.2, 21.6, 14)
    ..path(
      Path()..addArc(const Rect.fromLTRB(2.4, 9.2, 21.6, 18.8), 0, math.pi),
    );
}

void _sledgehammer(GlyphPen p) => p.turned(35, () {
  p
    ..box(7.4, 2.2, 16.6, 7.4, 1.2)
    ..line(12, 7.4, 12, 22.4);
});
