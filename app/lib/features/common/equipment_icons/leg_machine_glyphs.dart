import 'glyph_figures.dart';
import 'glyph_pen.dart';

/// Lower body machines of the gym catalogue, by icon key: a small figure on
/// each, seen from the side unless the legs move sideways.
const legMachineGlyphs = <String, GlyphDrawing>{
  'leg-press': _legPress,
  'hack-squat': _hackSquat,
  'belt-squat': _beltSquat,
  'leg-extension': _legExtension,
  'seated-leg-curl': _seatedLegCurl,
  'lying-leg-curl': _lyingLegCurl,
  'standing-leg-curl': _standingLegCurl,
  'hip-abductor': _hipAbductor,
  'hip-adductor': _hipAdductor,
  'hip-thrust': _hipThrust,
  'glute-kickback': _gluteKickback,
  'standing-calf': _standingCalf,
  'seated-calf': _seatedCalf,
};

void _legPress(GlyphPen p) {
  // Reclined in the seat, feet on a sled that runs up a 45 degree rail.
  p
    ..line(2.4, 20.6, 21.6, 20.6)
    ..line(11, 20.6, 21.4, 10.2)
    ..pad(13.4, 6.6, 18.2, 11.4, 2.6)
    ..pad(3, 8.8, 5.4, 15.6, 2.6)
    ..pad(5.8, 17.6, 10, 17.6, 2.6)
    ..line(7.6, 19, 7.6, 20.6)
    ..head(4.4, 6)
    ..line(5.8, 8.6, 7.4, 15.2)
    ..polyline([7.4, 15.2, 10.4, 9.6, 14.6, 9.2]);
}

void _hackSquat(GlyphPen p) {
  // Back against a steep sled, knees bent over an angled foot plate.
  p
    ..line(2.4, 20.6, 21.6, 20.6)
    ..line(3.6, 2.8, 10.6, 20.6)
    ..pad(6.6, 7.6, 9, 13.8, 2.4)
    ..head(9.4, 3.8)
    ..line(10, 6.4, 12.2, 12.6)
    ..polyline([12.2, 12.6, 17, 12.4, 17.4, 17.6])
    ..pad(14.6, 19, 20, 17.4, 2.4);
}

void _beltSquat(GlyphPen p) {
  // Squatting on a platform, a chain from the hip belt through the deck.
  p
    ..head(12, 3)
    ..line(11.8, 5.4, 9.8, 11)
    ..polyline([9.8, 11, 14.4, 12.6, 13.6, 16.6])
    ..line(11.4, 7.2, 15.6, 9)
    ..line(9.8, 11, 9.8, 15.4)
    ..pad(3.6, 17.8, 7.2, 17.8, 2.4)
    ..pad(12.4, 17.8, 20.4, 17.8, 2.4)
    ..line(9.8, 15.4, 9.8, 20.6)
    ..line(2.4, 20.6, 21.6, 20.6);
}

void _legExtension(GlyphPen p) {
  // Seated, shins lifting a roller pad.
  seatedFromSide(p, shins: false);
  p
    ..line(13, 15.2, 18.4, 12)
    ..circle(17.4, 9.4, 1.6)
    ..line(12.6, 20.6, 21, 20.6)
    ..line(15.4, 20.6, 15.4, 16.6);
}

void _seatedLegCurl(GlyphPen p) {
  // Seated, legs out straight: a pad over the thighs, a roller under the
  // heels.
  seatedFromSide(p, shins: false);
  p
    ..line(13, 15.2, 20, 15.2)
    ..pad(11, 12, 15.6, 12, 2.4)
    ..circle(19, 17.8, 1.6)
    ..line(12.6, 20.6, 21.4, 20.6);
}

void _lyingLegCurl(GlyphPen p) {
  // Face down on a bench, heels curling a roller up.
  p
    ..pad(3, 13.4, 17.4, 13.4, 2.8)
    ..line(5.6, 14.9, 5.6, 20.6)
    ..line(15, 14.9, 15, 20.6)
    ..line(3.4, 20.6, 17.4, 20.6)
    ..head(3.6, 9.4)
    ..line(5.8, 10.8, 16, 10.8)
    ..line(16, 10.8, 19.4, 5)
    ..circle(21, 6.6, 1.6);
}

void _standingLegCurl(GlyphPen p) {
  // Standing on one leg, the other heel curling a roller up behind.
  p
    ..head(12.6, 3.6)
    ..line(12.4, 6, 12, 12.6)
    ..line(12, 12.6, 12, 20.6)
    ..polyline([12, 12.6, 12.6, 16.6, 8, 14.6])
    ..circle(6.6, 15.8, 1.6)
    ..pad(15.2, 11.6, 15.2, 16.4, 2.4)
    ..polyline([12.4, 7.8, 16.4, 9.4])
    ..line(17.6, 3, 17.6, 20.6)
    ..line(7.4, 20.6, 21, 20.6);
}

/// From the front: seated with the knees apart; the pads and arrows are
/// the machine's.
void _hipMachine(GlyphPen p) {
  p
    ..head(12, 3.4)
    ..line(12, 5.8, 12, 12.6)
    ..line(9.4, 7, 14.6, 7)
    ..pad(8.6, 13.8, 15.4, 13.8, 2.4)
    ..polyline([10, 15.2, 7.4, 16.4, 7.4, 21])
    ..polyline([14, 15.2, 16.6, 16.4, 16.6, 21]);
}

void _hipAbductor(GlyphPen p) {
  _hipMachine(p);
  p
    ..solidBox(3.4, 14.6, 5, 20.4)
    ..solidBox(19, 14.6, 20.6, 20.4)
    ..arrow(6.4, 10, 2.6, 10, 1.4)
    ..arrow(17.6, 10, 21.4, 10, 1.4);
}

void _hipAdductor(GlyphPen p) {
  _hipMachine(p);
  p
    ..solidBox(9.6, 16.6, 11.2, 21)
    ..solidBox(12.8, 16.6, 14.4, 21)
    ..arrow(2.6, 10, 6.4, 10, 1.4)
    ..arrow(21.4, 10, 17.6, 10, 1.4);
}

void _hipThrust(GlyphPen p) {
  // Shoulders on a bench, hips driving a pad up.
  p
    ..pad(2.4, 13.4, 6.2, 13.4, 2.6)
    ..line(4.4, 14.8, 4.4, 20.6)
    ..line(2.4, 20.6, 21.6, 20.6)
    ..head(3.2, 9.4)
    ..line(5.4, 11, 12.2, 10.6)
    ..polyline([12.2, 10.6, 16.6, 12.6, 16.8, 20.6])
    ..pad(10.2, 7.6, 14.6, 7.6, 2.4)
    ..line(14.6, 7.6, 20.4, 4.4)
    ..arrow(19.4, 15.4, 19.4, 9.4, 1.6);
}

void _gluteKickback(GlyphPen p) {
  // Leaning on a chest pad, one leg pushing a foot plate up and back.
  p
    ..head(19.2, 5.4)
    ..line(17.2, 7, 10.6, 10.4)
    ..polyline([10.6, 10.4, 11.4, 15.4, 11, 20.6])
    ..polyline([10.6, 10.4, 6.6, 9.6, 3.6, 5.8])
    ..line(1.6, 7.6, 5.2, 4.4)
    ..pad(13.6, 12, 18.4, 10, 2.4)
    ..line(16.2, 12.4, 16.2, 20.6)
    ..line(7.4, 20.6, 21.4, 20.6);
}

void _standingCalf(GlyphPen p) {
  // Standing under shoulder pads, heels raised off a block.
  p
    ..head(9.8, 2.8)
    ..pad(7, 6.4, 13.6, 6.4, 2)
    ..line(14.6, 6.4, 19.6, 6.4)
    ..line(19.6, 2.6, 19.6, 20.6)
    ..line(9.8, 7.6, 9.8, 13.4)
    ..polyline([9.8, 13.4, 10.4, 17, 12.8, 18.4])
    ..box(11.6, 18.6, 16.6, 20.6, 0.6)
    ..line(2.4, 20.6, 21.6, 20.6)
    ..arrow(5, 18, 5, 12.6, 1.6);
}

void _seatedCalf(GlyphPen p) {
  // Seated, a pad over the knees, heels raised off a block.
  seatedFromSide(p, shins: false, backPad: false);
  p
    ..pad(9.8, 12.4, 14.6, 12.4, 2.4)
    ..line(14.6, 12.4, 20.4, 9.6)
    ..line(13, 15.2, 13.6, 18.6)
    ..line(13.6, 18.6, 16.4, 18.6)
    ..box(14, 18.8, 18.6, 20.6, 0.6)
    ..line(12.6, 20.6, 21.6, 20.6)
    ..arrow(20.6, 18, 20.6, 13.4, 1.6);
}
