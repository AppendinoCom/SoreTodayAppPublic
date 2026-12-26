import 'glyph_pen.dart';

/// Benches and racks of the gym catalogue, by icon key, seen from the side
/// unless a rack reads better from the front. The Smith machine, pull-up bar
/// and dip station keep their coarse drawings.
const rackGlyphs = <String, GlyphDrawing>{
  'flat-bench': _flatBench,
  'adjustable-bench': _adjustableBench,
  'incline-bench': _inclineBench,
  'decline-bench': _declineBench,
  'bench-press-station': _benchPressStation,
  'preacher-bench': _preacherBench,
  'squat-rack': _squatRack,
  'power-rack': _powerRack,
  'captains-chair': _captainsChair,
  'roman-chair': _romanChair,
  'ghd': _gluteHamDeveloper,
  'landmine': _landmine,
  'plyo-box': _plyoBox,
  'step-platform': _stepPlatform,
};

void _flatBench(GlyphPen p) {
  p
    ..pad(3.6, 11, 20.4, 11)
    ..line(6.4, 12.5, 6.4, 20.6)
    ..line(17.6, 12.5, 17.6, 20.6)
    ..line(4, 20.6, 8.8, 20.6)
    ..line(15.2, 20.6, 20, 20.6);
}

void _adjustableBench(GlyphPen p) {
  // The back rests on a ladder of holes.
  p
    ..pad(11.6, 13, 20, 13)
    ..pad(10.4, 13, 4.6, 5)
    ..line(8.2, 11, 12, 17.6)
    ..dot(13.6, 17.6, 0.8)
    ..dot(15.6, 17.6, 0.8)
    ..dot(17.6, 17.6, 0.8)
    ..line(4, 20.6, 20.4, 20.6)
    ..line(5.4, 20.6, 10.6, 14.6)
    ..line(18.4, 14.6, 18.4, 20.6);
}

void _inclineBench(GlyphPen p) {
  p
    ..pad(12.4, 14.6, 17.6, 14.6)
    ..pad(10.8, 14.6, 4.4, 7)
    ..line(15, 16.2, 15, 20.6)
    ..line(6.8, 12.4, 6.8, 20.6)
    ..line(4.4, 20.6, 17.6, 20.6);
}

void _declineBench(GlyphPen p) {
  p
    ..pad(3.6, 15.6, 15.6, 9.6)
    ..circle(18.8, 7, 1.6)
    ..circle(18.8, 12.2, 1.6)
    ..line(16.8, 11.4, 16.8, 20.6)
    ..line(5.6, 16.4, 5.6, 20.6)
    ..line(3.6, 20.6, 20.4, 20.6);
}

void _benchPressStation(GlyphPen p) {
  // A bench under uprights; the loaded bar rests on the hooks.
  p
    ..pad(3, 14, 15, 14)
    ..line(6, 15.5, 6, 20.6)
    ..line(17.6, 3.6, 17.6, 20.6)
    ..line(15.2, 20.6, 21, 20.6)
    ..line(3.8, 20.6, 8.2, 20.6)
    ..circle(15, 7.6, 3.6)
    ..dot(15, 7.6, 1);
}

void _preacherBench(GlyphPen p) {
  p
    ..pad(3.6, 14.4, 9, 14.4)
    ..pad(11.2, 7.4, 17.2, 13.4)
    ..line(6.4, 16, 6.4, 20.6)
    ..line(13.4, 12, 13.4, 20.6)
    ..line(3.6, 20.6, 17, 20.6)
    ..circle(19.4, 15.6, 1.6);
}

void _squatRack(GlyphPen p) {
  // Two stands with hooks, a loaded bar across them.
  p
    ..line(6, 5, 6, 20.6)
    ..line(18, 5, 18, 20.6)
    ..line(3, 20.6, 9, 20.6)
    ..line(15, 20.6, 21, 20.6)
    ..line(1.6, 9.6, 22.4, 9.6)
    ..box(2.2, 6.2, 4.4, 13, 1)
    ..box(19.6, 6.2, 21.8, 13, 1)
    ..polyline([6, 11.6, 7.6, 11.6, 7.6, 10.4]);
}

void _powerRack(GlyphPen p) {
  // A cage of four posts: the back two show between the front two.
  p
    ..line(3.4, 2.6, 3.4, 21)
    ..line(20.6, 2.6, 20.6, 21)
    ..line(3.4, 2.6, 20.6, 2.6)
    ..line(7.4, 5.4, 7.4, 18.4)
    ..line(16.6, 5.4, 16.6, 18.4)
    ..line(3.4, 2.6, 7.4, 5.4)
    ..line(20.6, 2.6, 16.6, 5.4)
    ..line(3.4, 21, 7.4, 18.4)
    ..line(20.6, 21, 16.6, 18.4)
    ..line(3.4, 15, 7.4, 13.6)
    ..line(20.6, 15, 16.6, 13.6)
    ..line(1.4, 9.4, 22.6, 9.4);
}

void _captainsChair(GlyphPen p) {
  // Back to the pad, forearms on the arm rests, knees raised.
  p
    ..pad(19, 3.6, 19, 13, 2.6)
    ..line(19, 14.4, 19, 20.6)
    ..pad(5.8, 10, 11.6, 10, 2.4)
    ..head(14, 3.8)
    ..line(14, 6.2, 14, 13.6)
    ..line(14, 7.6, 6.8, 7.6)
    ..polyline([14, 13.6, 7.6, 13.6, 7.6, 18])
    ..line(19, 15, 14.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6);
}

void _romanChair(GlyphPen p) {
  // A 45 degree hyperextension: hip pad high, heels held low.
  p
    ..line(3, 20.6, 21, 20.6)
    ..line(5, 20.6, 16.4, 9.2)
    ..pad(13.4, 7, 18.2, 11.8, 2.8)
    ..circle(6.2, 15.4, 1.6)
    ..line(16.4, 11.6, 16.4, 20.6)
    ..head(20.2, 15.4)
    ..polyline([7.6, 16.6, 14.8, 9.6, 19.4, 13.2]);
}

void _gluteHamDeveloper(GlyphPen p) {
  // The round thigh pad in front, the foot plate with rollers behind.
  p
    ..circle(6.6, 10, 3.4)
    ..line(6.6, 13.4, 6.6, 20.6)
    ..line(6.6, 15, 19.6, 15)
    ..line(19.6, 6, 19.6, 20.6)
    ..circle(16.8, 7.8, 1.4)
    ..circle(16.8, 11.4, 1.4)
    ..line(3, 20.6, 21.6, 20.6);
}

void _landmine(GlyphPen p) {
  // A bar on a floor pivot, loaded at its free end.
  p
    ..line(2.4, 20.6, 21.6, 20.6)
    ..box(3, 17.2, 7, 20.6, 1)
    ..line(5, 17.8, 19.6, 4.4)
    ..pad(12.8, 6.4, 17.6, 11.6, 2.8)
    ..dot(5, 18.8, 0.9);
}

void _plyoBox(GlyphPen p) {
  p
    ..box(2.6, 9, 16.6, 21)
    ..polyline([2.6, 9, 7.4, 4.2, 21.4, 4.2, 16.6, 9])
    ..polyline([21.4, 4.2, 21.4, 16.2, 16.6, 21])
    ..box(7, 12.4, 12.2, 14.4, 1);
}

void _stepPlatform(GlyphPen p) {
  p
    ..pad(3, 11.6, 21, 11.6, 3.2)
    ..box(4.6, 13.2, 9, 18.4, 1)
    ..box(15, 13.2, 19.4, 18.4, 1)
    ..line(2.4, 20.6, 21.6, 20.6);
}
