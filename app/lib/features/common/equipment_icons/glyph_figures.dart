import 'glyph_pen.dart';

/// Where the shoulder of [seatedFromSide] is; arms start here.
const sideShoulderX = 7.8;
const sideShoulderY = 9.6;

/// A figure seated on a machine, seen from the side and facing right: the
/// seat, the head, the torso and the thighs, and unless the machine works
/// the legs, the shins. The arms are the machine's to draw.
void seatedFromSide(GlyphPen p, {bool backPad = true, bool shins = true}) {
  p
    ..pad(4.4, 17.4, 11.6, 17.4, 2.8)
    ..line(8, 18.9, 8, 20.6)
    ..line(3.4, 20.6, 12.6, 20.6)
    ..head(7.8, 6.4)
    ..line(7.8, 8.8, 7.8, 15.2)
    ..line(7.8, 15.2, 13, 15.2);
  if (backPad) p.pad(4.2, 7.6, 4.2, 14.4, 2.6);
  if (shins) p.line(13, 15.2, 13.6, 20.6);
}

/// A figure seated on a machine, seen from the front: the head, the torso,
/// the seat and the legs. The arms are the machine's to draw.
void seatedFromFront(GlyphPen p) {
  p
    ..head(12, 4.8)
    ..line(12, 7.2, 12, 14.4)
    ..pad(7.4, 15.6, 16.6, 15.6, 2.4)
    ..line(9.8, 17, 9.4, 21)
    ..line(14.2, 17, 14.6, 21);
}
