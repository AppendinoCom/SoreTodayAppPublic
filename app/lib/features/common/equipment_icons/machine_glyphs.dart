import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'glyph_figures.dart';
import 'glyph_pen.dart';

/// Upper body and trunk machines of the gym catalogue, by icon key: a
/// small figure on each, the arrow shows which way it moves.
const machineGlyphs = <String, GlyphDrawing>{
  'chest-press': _chestPress,
  'incline-chest-press': _inclineChestPress,
  'pec-deck': _pecDeck,
  'shoulder-press': _shoulderPress,
  'lateral-raise': _lateralRaise,
  'row-machine': _rowMachine,
  't-bar-row': _tBarRow,
  'pullover': _pullover,
  'assisted-pull-up': _assistedPullUp,
  'bicep-curl': _bicepCurl,
  'triceps-machine': _tricepsMachine,
  'back-extension': _backExtension,
  'reverse-hyper': _reverseHyper,
  'ab-crunch': _abCrunch,
  'rotary-torso': _rotaryTorso,
};

const _x = sideShoulderX;
const _y = sideShoulderY;

void _chestPress(GlyphPen p) {
  seatedFromSide(p);
  p
    ..line(_x, _y + 0.4, 16, _y + 0.4)
    ..line(16, 7.6, 16, 12.4)
    ..line(16, 7.6, 20.4, 3)
    ..line(20.4, 3, 20.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6)
    ..arrow(16.4, 15.4, 19.6, 15.4, 1.6);
}

void _inclineChestPress(GlyphPen p) {
  // Leaning back, pressing up and forward.
  p
    ..pad(4.4, 17.4, 11.6, 17.4, 2.8)
    ..line(8, 18.9, 8, 20.6)
    ..line(3.4, 20.6, 21.6, 20.6)
    ..pad(2.6, 8.8, 5, 14.6, 2.6)
    ..head(5, 6.4)
    ..line(6, 8.8, 8, 15.2)
    ..polyline([8, 15.2, 13, 15.2, 13.6, 20.6])
    ..line(6.4, 10, 13.6, 5.4)
    ..line(12.4, 3.6, 14.8, 7.2)
    ..line(14.8, 7.2, 20.4, 7.2)
    ..line(20.4, 3, 20.4, 20.6);
}

void _pecDeck(GlyphPen p) {
  // From the front: forearms on two pads that close in front.
  seatedFromFront(p);
  p
    ..polyline([5.4, 6, 5.4, 9, 18.6, 9, 18.6, 6])
    ..pad(3.2, 4.4, 3.2, 11.6, 2.6)
    ..pad(20.8, 4.4, 20.8, 11.6, 2.6)
    ..arrow(7.4, 12.6, 9.2, 12.6, 1.4)
    ..arrow(16.6, 12.6, 14.8, 12.6, 1.4);
}

void _shoulderPress(GlyphPen p) {
  seatedFromSide(p);
  p
    ..polyline([_x, _y + 0.4, 11.6, 10.6, 11.6, 3.6])
    ..line(10, 3.6, 13.2, 3.6)
    ..line(13.2, 3.6, 20.4, 7.4)
    ..line(20.4, 3, 20.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6)
    ..arrow(16, 14.6, 16, 10.4, 1.6);
}

void _lateralRaise(GlyphPen p) {
  // From the front: arms out to the sides, pads on the elbows lifting.
  seatedFromFront(p);
  p
    ..line(3.4, 9, 20.6, 9)
    ..pad(3.8, 6.4, 7.6, 6.4, 2.2)
    ..pad(16.4, 6.4, 20.2, 6.4, 2.2)
    ..arrow(5.6, 13.6, 5.6, 10.8, 1.4)
    ..arrow(18.4, 13.6, 18.4, 10.8, 1.4);
}

void _rowMachine(GlyphPen p) {
  // Chest on a pad, handles pulled back.
  seatedFromSide(p, backPad: false);
  p
    ..pad(11, 11.6, 11, 14.2, 2.6)
    ..line(_x, _y + 0.4, 16, _y + 0.4)
    ..line(16, 7.6, 16, 12.4)
    ..line(16, 12.4, 20.4, 18.4)
    ..line(20.4, 3, 20.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6)
    ..arrow(19.6, 5.2, 14.6, 5.2, 1.6);
}

void _tBarRow(GlyphPen p) {
  // Bent over a bar on a floor pivot, loaded at the far end.
  p
    ..line(2, 20.6, 22, 20.6)
    ..dot(3, 19.6, 1.1)
    ..line(3, 19.6, 20.4, 12.4)
    ..pad(16.6, 10.6, 18.9, 16.2, 2.8)
    ..head(16.4, 4.4)
    ..line(14.2, 6.6, 8, 10.6)
    ..polyline([8, 10.6, 11, 15, 8.8, 20.6])
    ..line(13.2, 7.2, 13.6, 14.6)
    ..line(12.4, 14.6, 14.8, 14.6);
}

void _pullover(GlyphPen p) {
  // Arms sweep from overhead down to the front.
  seatedFromSide(p);
  p
    ..line(_x, _y, 10.6, 2.8)
    ..line(9.2, 2.6, 12.4, 2.6)
    ..arcArrow(_x, _y, 7.6, -58, 54, 1.6)
    ..line(20.4, 3, 20.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6);
}

void _assistedPullUp(GlyphPen p) {
  // From the front: kneeling on a pad that pushes up, pulling to the
  // handles.
  p
    ..line(3, 2.4, 3, 20.6)
    ..line(21, 2.4, 21, 20.6)
    ..line(3, 3.4, 8.2, 3.4)
    ..line(15.8, 3.4, 21, 3.4)
    ..polyline([7.2, 3.4, 10, 9.6, 14, 9.6, 16.8, 3.4])
    ..head(12, 6.6)
    ..line(12, 9.6, 12, 14.4)
    ..polyline([10.4, 18, 10.6, 14.4, 13.4, 14.4, 13.6, 18])
    ..pad(7.6, 19.2, 16.4, 19.2, 2.4)
    ..arrow(6, 18, 6, 12.6, 1.4)
    ..arrow(18, 18, 18, 12.6, 1.4);
}

void _bicepCurl(GlyphPen p) {
  // Upper arms on a sloped pad, forearms curling up.
  seatedFromSide(p, backPad: false);
  p
    ..pad(9.4, 11.4, 14.8, 14.2, 2.4)
    ..polyline([_x, _y + 0.2, 13.8, 11, 15.2, 5])
    ..line(13.6, 4.6, 16.8, 5.4)
    ..line(15.8, 14.6, 18.4, 20.6)
    ..line(12.6, 20.6, 21.6, 20.6);
}

void _tricepsMachine(GlyphPen p) {
  // From the front: handles at the sides pushed down.
  seatedFromFront(p);
  p
    ..polyline([7.2, 13.6, 6.2, 10, 17.8, 10, 16.8, 13.6])
    ..line(4.8, 13.6, 8.4, 13.6)
    ..line(15.6, 13.6, 19.2, 13.6)
    ..arrow(3, 6.4, 3, 11.6, 1.4)
    ..arrow(21, 6.4, 21, 11.6, 1.4);
}

void _backExtension(GlyphPen p) {
  // Seated, leaning back against a pad behind the shoulders.
  p
    ..pad(5.6, 17.4, 12.4, 17.4, 2.8)
    ..line(9, 18.9, 9, 20.6)
    ..line(3.4, 20.6, 21, 20.6)
    ..line(9.4, 15.2, 6.6, 9.6)
    ..head(5.8, 6.8)
    ..polyline([9.4, 15.2, 14.6, 15.2, 15.2, 20.6])
    ..pad(3.6, 10.6, 4.8, 13.4, 2.4)
    ..polyline([7.2, 10.8, 10.4, 12, 8.4, 13.6])
    ..arcArrow(9.4, 15.2, 13, -72, -30, 1.6);
}

void _reverseHyper(GlyphPen p) {
  // Lying face down on a high pad, legs swinging up behind.
  p
    ..pad(3.6, 11.4, 13.4, 11.4, 2.8)
    ..line(8.6, 12.9, 8.6, 20.6)
    ..line(4.4, 20.6, 21, 20.6)
    ..head(3.6, 7.6)
    ..line(5.6, 8.6, 13.6, 8.6)
    ..line(13.6, 8.6, 17.4, 16.4)
    ..line(15.4, 12.4, 15.6, 20.6)
    ..arcArrow(13.6, 8.6, 9.6, 80, -40, 1.6);
}

void _abCrunch(GlyphPen p) {
  // Seated, curling the trunk forward with the handles over the shoulders.
  p
    ..pad(4.4, 17.4, 11.6, 17.4, 2.8)
    ..line(8, 18.9, 8, 20.6)
    ..line(3.4, 20.6, 21, 20.6)
    ..line(7.8, 15.2, 11.6, 9.6)
    ..head(13.8, 8)
    ..polyline([7.8, 15.2, 13, 15.2, 13.6, 20.6])
    ..polyline([11.6, 9.6, 9.6, 6.6, 12, 4.6])
    ..line(12, 4.6, 4.4, 3.6)
    ..line(4.4, 3.6, 4.4, 16)
    ..arcArrow(7.8, 15.2, 12.2, -70, 35, 1.6);
}

void _rotaryTorso(GlyphPen p) {
  // From the front: the trunk turning on a fixed seat.
  seatedFromFront(p);
  p
    ..line(8.6, 9.2, 15.4, 9.2)
    ..path(
      Path()..addArc(
        const Rect.fromLTRB(3.6, 7.4, 20.4, 13.4),
        160 * math.pi / 180,
        -140 * math.pi / 180,
      ),
    )
    ..arrow(19.1, 11.3, 19.9, 9.9, 1.6);
}
