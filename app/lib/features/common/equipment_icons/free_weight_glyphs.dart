import 'package:flutter/painting.dart';

import 'glyph_pen.dart';

/// Free weights of the gym catalogue, by icon key. Dumbbell, barbell,
/// kettlebell, EZ and trap bar and the balls keep their coarse drawings.
const freeWeightGlyphs = <String, GlyphDrawing>{
  'adjustable-dumbbell': _adjustableDumbbell,
  'dumbbell-handle': _dumbbellHandle,
  'safety-squat-bar': _safetySquatBar,
  'fixed-barbell': _fixedBarbell,
  'plate': _plate,
  'slam-ball': _slamBall,
  'sandbag': _sandbag,
  'vest': _vest,
  'dip-belt': _dipBelt,
  'ankle-weight': _ankleWeight,
};

void _adjustableDumbbell(GlyphPen p) {
  // Stacked plates on a handle, resting in its cradle.
  p
    ..line(9, 11, 15, 11)
    ..box(3, 6, 9, 16)
    ..line(5, 6, 5, 16)
    ..line(7, 6, 7, 16)
    ..box(15, 6, 21, 16)
    ..line(17, 6, 17, 16)
    ..line(19, 6, 19, 16)
    ..polyline([1.8, 16.8, 3, 20, 21, 20, 22.2, 16.8]);
}

void _dumbbellHandle(GlyphPen p) => p.turned(-35, () {
  p
    ..line(2.4, 12, 21.6, 12)
    ..solidBox(8.4, 9.4, 10, 14.6)
    ..solidBox(14, 9.4, 15.6, 14.6)
    ..box(3.8, 7, 7, 17);
});

void _safetySquatBar(GlyphPen p) {
  // A padded yoke with handles reaching forward, plates at the ends.
  p
    ..pad(8.4, 8.6, 15.6, 8.6, 3.6)
    ..line(4.2, 8.6, 6.6, 8.6)
    ..line(17.4, 8.6, 19.8, 8.6)
    ..box(1.8, 4.6, 4.2, 12.6, 1)
    ..box(19.8, 4.6, 22.2, 12.6, 1)
    ..polyline([9.6, 10.4, 8.4, 15.6, 6.6, 20])
    ..polyline([14.4, 10.4, 15.6, 15.6, 17.4, 20]);
}

void _fixedBarbell(GlyphPen p) {
  // Two short bars with their plates welded on, in a rack.
  for (final y in [7.0, 15.0]) {
    p
      ..line(7, y, 17, y)
      ..box(3, y - 3, 7, y + 3, 2)
      ..box(17, y - 3, 21, y + 3, 2);
  }
  p
    ..line(12, 18, 12, 21)
    ..line(8, 21, 16, 21);
}

void _plate(GlyphPen p) {
  p
    ..circle(12, 12, 9)
    ..circle(12, 12, 2.4)
    ..box(4.8, 10.6, 7.8, 13.4, 1.4)
    ..box(16.2, 10.6, 19.2, 13.4, 1.4);
}

void _slamBall(GlyphPen p) {
  p
    ..circle(12, 11.6, 7.6)
    ..path(
      Path()
        ..moveTo(4.6, 9.8)
        ..quadraticBezierTo(12, 14.4, 19.4, 9.8),
    )
    ..line(5, 21, 19, 21)
    ..line(3.4, 19.4, 1.8, 18.2)
    ..line(20.6, 19.4, 22.2, 18.2);
}

void _sandbag(GlyphPen p) {
  p
    ..box(2.6, 9.4, 21.4, 19.4, 4.4)
    ..arc(9, 9.4, 2.4, 180, 180)
    ..arc(15, 9.4, 2.4, 180, 180)
    ..line(6.8, 9.4, 6.8, 19.4)
    ..line(17.2, 9.4, 17.2, 19.4);
}

void _vest(GlyphPen p) {
  p
    ..polygon([
      7,
      3,
      9.6,
      3,
      12,
      7,
      14.4,
      3,
      17,
      3,
      19,
      7.4,
      19,
      20.6,
      5,
      20.6,
      5,
      7.4,
    ])
    ..line(5, 13, 19, 13)
    ..line(9.7, 13, 9.7, 20.6)
    ..line(14.3, 13, 14.3, 20.6);
}

void _dipBelt(GlyphPen p) {
  p
    ..oval(3, 3, 21, 9)
    ..line(7, 8.2, 12, 14)
    ..line(17, 8.2, 12, 14)
    ..circle(12, 17.8, 3.6)
    ..dot(12, 17.8, 0.9);
}

void _ankleWeight(GlyphPen p) {
  // A cuff around the ankle of a lower leg.
  p
    ..line(9, 2.4, 9, 9)
    ..line(14.6, 2.4, 14.6, 9)
    ..box(6.6, 9, 17, 14.4, 1.6)
    ..line(9, 14.4, 9, 19.6)
    ..polyline([14.6, 14.4, 14.6, 15.6, 20.4, 18.2, 20.4, 20.6, 9.6, 20.6]);
}
