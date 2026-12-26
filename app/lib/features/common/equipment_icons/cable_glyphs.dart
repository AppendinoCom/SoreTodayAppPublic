import 'package:flutter/painting.dart';

import 'glyph_pen.dart';

/// Cable stations and their attachments of the gym catalogue, by icon key.
const cableGlyphs = <String, GlyphDrawing>{
  'dual-cable': _dualCable,
  'cable-crossover': _cableCrossover,
  'single-cable': _singleCable,
  'lat-pulldown': _latPulldown,
  'seated-row': _seatedRow,
  'rope-attachment': _ropeAttachment,
  'straight-bar-attachment': _straightBar,
  'v-bar': _vBar,
  'lat-bar': _latBar,
  'd-handle': _dHandle,
  'ankle-strap': _ankleStrap,
};

void _dualCable(GlyphPen p) {
  // Two columns with pulleys set at their own heights, the stack between.
  p
    ..line(3.4, 2.8, 3.4, 20.6)
    ..line(20.6, 2.8, 20.6, 20.6)
    ..line(3.4, 2.8, 20.6, 2.8)
    ..line(1.8, 20.6, 22.2, 20.6)
    ..circle(6, 6.6, 1.4)
    ..line(6, 8, 6, 11.6)
    ..polygon([4.8, 11.6, 7.2, 11.6, 6, 13.6])
    ..circle(18, 12.6, 1.4)
    ..line(18, 14, 18, 17)
    ..polygon([16.8, 17, 19.2, 17, 18, 19])
    ..line(12, 2.8, 12, 9.4)
    ..box(9.6, 9.4, 14.4, 20.6, 1)
    ..line(9.6, 13, 14.4, 13)
    ..line(9.6, 16.6, 14.4, 16.6);
}

void _cableCrossover(GlyphPen p) {
  // A figure between two high pulleys, pulling both cables together.
  p
    ..line(2.4, 2.6, 2.4, 20.6)
    ..line(21.6, 2.6, 21.6, 20.6)
    ..circle(4.6, 4.4, 1.4)
    ..circle(19.4, 4.4, 1.4)
    ..line(5.6, 5.4, 10.6, 12.6)
    ..line(18.4, 5.4, 13.4, 12.6)
    ..head(12, 6.4)
    ..polyline([10.6, 12.6, 12, 9.4, 13.4, 12.6])
    ..line(12, 9.4, 12, 15)
    ..polyline([9.6, 20.6, 12, 15, 14.4, 20.6]);
}

void _singleCable(GlyphPen p) {
  p
    ..line(5, 3, 5, 20.6)
    ..line(11, 3, 11, 20.6)
    ..line(5, 3, 11, 3)
    ..line(2.8, 20.6, 13.2, 20.6)
    ..solidBox(6.6, 13.6, 9.4, 15.4)
    ..solidBox(6.6, 16.6, 9.4, 18.4)
    ..line(8, 3, 8, 13.6)
    ..line(11, 7, 14, 7)
    ..circle(15.4, 7, 1.4)
    ..line(16, 8.4, 19, 15)
    ..polygon([17.4, 15, 20.6, 15, 19, 18]);
}

void _latPulldown(GlyphPen p) {
  // Seen from the front: a wide bar pulled down to the chest.
  p
    ..circle(12, 2.8, 1.4)
    ..line(12, 4.2, 12, 6.4)
    ..polyline([2.2, 8.4, 3.4, 6.4, 20.6, 6.4, 21.8, 8.4])
    ..line(5.6, 6.4, 9.2, 12)
    ..line(18.4, 6.4, 14.8, 12)
    ..head(12, 10)
    ..line(9.2, 12.6, 14.8, 12.6)
    ..line(12, 12.6, 12, 17.4)
    ..line(7.4, 17.6, 16.6, 17.6)
    ..line(9.4, 17.6, 8.6, 21)
    ..line(14.6, 17.6, 15.4, 21);
}

void _seatedRow(GlyphPen p) {
  // Seen from the side: seated, feet braced, handle pulled to the waist.
  p
    ..line(2, 20.6, 22, 20.6)
    ..pad(3.6, 17.4, 8.8, 17.4, 2.6)
    ..head(6.8, 5.6)
    ..line(6.8, 8, 7, 15.6)
    ..polyline([7, 15.6, 12, 12.4, 15.6, 15.8])
    ..line(16.4, 12.4, 16.4, 18.4)
    ..polyline([7, 9.4, 9, 12.6, 11.8, 11.4])
    ..line(11.8, 11.4, 19.6, 15.8)
    ..circle(20.6, 17, 1.4);
}

void _ropeAttachment(GlyphPen p) {
  p
    ..circle(12, 3.8, 1.8)
    ..line(12, 5.6, 12, 8)
    ..path(
      Path()
        ..moveTo(12, 8)
        ..quadraticBezierTo(8.4, 11, 7.6, 17.6),
    )
    ..path(
      Path()
        ..moveTo(12, 8)
        ..quadraticBezierTo(15.6, 11, 16.4, 17.6),
    )
    ..dot(7.4, 19.4, 2)
    ..dot(16.6, 19.4, 2);
}

void _straightBar(GlyphPen p) {
  p
    ..circle(12, 6, 1.8)
    ..line(12, 7.8, 12, 13)
    ..line(2.6, 13, 21.4, 13)
    ..pad(3.6, 13, 7.6, 13, 3.2)
    ..pad(16.4, 13, 20.4, 13, 3.2);
}

void _vBar(GlyphPen p) {
  p
    ..circle(12, 3.8, 1.8)
    ..line(12, 5.6, 12, 10)
    ..polyline([4, 18.6, 12, 10, 20, 18.6])
    ..pad(4.6, 18.4, 7.6, 15.2, 3)
    ..pad(19.4, 18.4, 16.4, 15.2, 3);
}

void _latBar(GlyphPen p) {
  p
    ..circle(12, 5, 1.8)
    ..line(12, 6.8, 12, 10.6)
    ..polyline([1.8, 15.4, 4, 10.6, 20, 10.6, 22.2, 15.4]);
}

void _dHandle(GlyphPen p) {
  // A stirrup handle: a frame with a grip along its base.
  p
    ..circle(12, 3.6, 1.8)
    ..polygon([12, 5.4, 19.6, 18.6, 4.4, 18.6])
    ..pad(8.2, 15.4, 15.8, 15.4, 2.4);
}

void _ankleStrap(GlyphPen p) {
  // A padded strap laid out flat, a D-ring and a clip at one end.
  p
    ..box(2, 9.6, 14.6, 14.4, 2.4)
    ..line(5.4, 12, 11.4, 12)
    ..line(15.4, 9.2, 15.4, 14.8)
    ..arc(15.4, 12, 2.8, -90, 180)
    ..line(18.2, 12, 20.4, 12)
    ..arc(20.4, 9.6, 2.4, 90, -200);
}
