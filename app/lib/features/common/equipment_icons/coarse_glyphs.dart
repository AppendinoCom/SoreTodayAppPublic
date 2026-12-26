import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../../domain/library/equipment.dart';
import 'glyph_pen.dart';

/// The drawings of the coarse equipment vocabulary
/// (`domain/library/equipment.dart`).
const coarseGlyphs = <String, GlyphDrawing>{
  Equipment.bodyweight: _bodyweight,
  Equipment.barbell: _barbell,
  Equipment.dumbbell: _dumbbell,
  Equipment.kettlebell: _kettlebell,
  Equipment.ezBar: _ezBar,
  Equipment.trapBar: _trapBar,
  Equipment.cable: _cable,
  Equipment.machine: _machine,
  Equipment.smithMachine: _smithMachine,
  Equipment.sledMachine: _sledMachine,
  Equipment.band: _band,
  Equipment.pullUpBar: _pullUpBar,
  Equipment.dipStation: _dipStation,
  Equipment.bench: _bench,
  Equipment.addedWeight: _plate,
  Equipment.stabilityBall: _stabilityBall,
  Equipment.medicineBall: _medicineBall,
  Equipment.bosu: _bosu,
  Equipment.foamRoller: _foamRoller,
  Equipment.abWheel: _abWheel,
  Equipment.rope: _rope,
  Equipment.cardioMachine: _pulse,
};

void _bodyweight(GlyphPen p) {
  p
    ..circle(12, 4.9, 2.3)
    ..line(12, 9, 12, 14.4)
    ..line(12, 10, 6.6, 6.6)
    ..line(12, 10, 17.4, 6.6)
    ..line(12, 14.4, 7.8, 20.8)
    ..line(12, 14.4, 16.2, 20.8);
}

void _barbell(GlyphPen p) {
  p
    ..line(1.5, 12, 3, 12)
    ..line(8, 12, 16, 12)
    ..line(21, 12, 22.5, 12)
    ..box(3, 8.5, 5.5, 15.5, 1)
    ..box(5.5, 6, 8, 18, 1)
    ..box(16, 6, 18.5, 18, 1)
    ..box(18.5, 8.5, 21, 15.5, 1);
}

void _dumbbell(GlyphPen p) => p.turned(-35, () {
  p
    ..line(8.5, 12, 15.5, 12)
    ..box(5, 7.5, 8.5, 16.5)
    ..box(15.5, 7.5, 19, 16.5)
    ..box(2.6, 9.6, 5, 14.4, 1)
    ..box(19, 9.6, 21.4, 14.4, 1);
});

void _kettlebell(GlyphPen p) {
  p
    ..circle(12, 14.6, 6.4)
    ..path(
      Path()
        ..moveTo(8.4, 9.3)
        ..cubicTo(6.6, 3.6, 17.4, 3.6, 15.6, 9.3),
    );
}

void _ezBar(GlyphPen p) {
  p
    ..line(1.5, 12, 3.5, 12)
    ..line(20.5, 12, 22.5, 12)
    ..box(3.5, 7.5, 6, 16.5, 1)
    ..box(18, 7.5, 20.5, 16.5, 1)
    ..path(
      Path()
        ..moveTo(6, 12)
        ..lineTo(8, 12)
        ..lineTo(10, 10)
        ..lineTo(12, 13.6)
        ..lineTo(14, 10)
        ..lineTo(16, 12)
        ..lineTo(18, 12),
    );
}

void _trapBar(GlyphPen p) {
  p
    ..path(
      Path()
        ..moveTo(5, 12)
        ..lineTo(8.5, 6)
        ..lineTo(15.5, 6)
        ..lineTo(19, 12)
        ..lineTo(15.5, 18)
        ..lineTo(8.5, 18)
        ..close(),
    )
    ..line(5, 12, 1.5, 12)
    ..line(19, 12, 22.5, 12)
    ..line(10, 10, 10, 14)
    ..line(14, 10, 14, 14);
}

void _cable(GlyphPen p) {
  p
    ..line(3, 2.6, 11, 2.6)
    ..line(7, 2.6, 7, 3.6)
    ..circle(7, 6.6, 3)
    ..dot(7, 6.6, 0.8)
    ..line(9.6, 8.2, 15.5, 14)
    ..line(15.5, 14, 12.4, 19.4)
    ..line(15.5, 14, 18.6, 19.4)
    ..line(11.2, 19.4, 19.8, 19.4);
}

void _machine(GlyphPen p) {
  // A weight stack in its frame, hanging on the cable.
  p
    ..line(5, 3, 19, 3)
    ..line(6.6, 3, 6.6, 21)
    ..line(17.4, 3, 17.4, 21)
    ..line(4.6, 21, 19.4, 21)
    ..line(12, 3, 12, 8.6)
    ..box(9.2, 8.6, 14.8, 11.4, 0.8)
    ..box(9.2, 11.4, 14.8, 14.2, 0.8)
    ..box(9.2, 14.2, 14.8, 17, 0.8);
}

void _smithMachine(GlyphPen p) {
  p
    ..line(5, 3, 5, 21)
    ..line(19, 3, 19, 21)
    ..line(2.8, 21, 7.2, 21)
    ..line(16.8, 21, 21.2, 21)
    ..line(2.5, 10, 21.5, 10)
    ..box(7, 6.6, 9.2, 13.4, 1)
    ..box(14.8, 6.6, 17, 13.4, 1);
}

void _sledMachine(GlyphPen p) {
  p
    ..line(3, 21, 21, 21)
    ..line(4, 19.5, 16.6, 6.9)
    ..line(13.8, 4.1, 19.4, 9.7)
    ..circle(8.6, 12.4, 2.5)
    ..line(15.8, 20.8, 20.6, 15.2);
}

void _band(GlyphPen p) {
  // A tube with a handle at each end.
  Path handle(double tip, double grip) => Path()
    ..moveTo(tip, 12)
    ..lineTo(grip, 8.6)
    ..lineTo(grip, 15.4)
    ..close();
  p
    ..path(handle(7, 3))
    ..path(handle(17, 21))
    ..path(
      Path()
        ..moveTo(7, 12)
        ..cubicTo(9, 7.6, 10.6, 16.4, 12, 12)
        ..cubicTo(13.4, 7.6, 15, 16.4, 17, 12),
    );
}

void _pullUpBar(GlyphPen p) {
  p
    ..line(4.5, 4, 4.5, 21)
    ..line(19.5, 4, 19.5, 21)
    ..line(2.5, 6.5, 21.5, 6.5)
    ..line(2.6, 21, 6.4, 21)
    ..line(17.6, 21, 21.4, 21)
    ..box(8, 6.5, 10, 10, 1)
    ..box(14, 6.5, 16, 10, 1);
}

void _dipStation(GlyphPen p) {
  p
    ..line(2.5, 8, 13, 8)
    ..line(5, 8, 5, 21)
    ..line(11, 12.5, 21.5, 12.5)
    ..line(19, 12.5, 19, 21)
    ..line(3, 21, 7, 21)
    ..line(17, 21, 21, 21);
}

void _bench(GlyphPen p) {
  p
    ..box(3, 9, 21, 12.6, 1.6)
    ..line(6.6, 12.6, 5.2, 20)
    ..line(17.4, 12.6, 18.8, 20)
    ..line(3.4, 20, 7, 20)
    ..line(17, 20, 20.6, 20);
}

void _plate(GlyphPen p) {
  p
    ..circle(12, 12, 8.6)
    ..circle(12, 12, 3.2)
    ..dot(12, 12, 0.9);
}

void _stabilityBall(GlyphPen p) {
  p
    ..circle(12, 11.4, 8.4)
    ..path(
      Path()
        ..moveTo(4.4, 8.4)
        ..quadraticBezierTo(12, 13, 19.6, 8.4),
    )
    ..line(7, 21.4, 17, 21.4);
}

void _medicineBall(GlyphPen p) {
  p
    ..circle(12, 12, 8.6)
    ..path(
      Path()
        ..moveTo(6.2, 5.8)
        ..quadraticBezierTo(11.4, 12, 6.2, 18.2),
    )
    ..path(
      Path()
        ..moveTo(17.8, 5.8)
        ..quadraticBezierTo(12.6, 12, 17.8, 18.2),
    );
}

void _bosu(GlyphPen p) {
  p
    ..path(
      Path()
        ..moveTo(3.6, 16)
        ..cubicTo(3.6, 4.6, 20.4, 4.6, 20.4, 16),
    )
    ..box(2.4, 16, 21.6, 18.8, 1.2);
}

void _foamRoller(GlyphPen p) => p.turned(-18, () {
  p
    ..oval(3.4, 7.4, 8.2, 16.6)
    ..line(5.8, 7.4, 18.2, 7.4)
    ..line(5.8, 16.6, 18.2, 16.6)
    ..path(
      Path()..addArc(
        const Rect.fromLTRB(15.8, 7.4, 20.6, 16.6),
        -math.pi / 2,
        math.pi,
      ),
    );
});

void _abWheel(GlyphPen p) {
  p
    ..circle(12, 12, 6.2)
    ..circle(12, 12, 2)
    ..line(2.4, 12, 5.8, 12)
    ..line(18.2, 12, 21.6, 12);
}

void _rope(GlyphPen p) {
  p
    ..path(
      Path()
        ..moveTo(2.5, 9)
        ..cubicTo(5.5, 4.6, 8.5, 13.4, 12, 9)
        ..cubicTo(15.5, 4.6, 18.5, 13.4, 21.5, 9),
    )
    ..path(
      Path()
        ..moveTo(2.5, 15.4)
        ..cubicTo(5.5, 19.8, 8.5, 11, 12, 15.4)
        ..cubicTo(15.5, 19.8, 18.5, 11, 21.5, 15.4),
    );
}

void _pulse(GlyphPen p) {
  p.path(
    Path()
      ..moveTo(2.5, 13)
      ..lineTo(7.4, 13)
      ..lineTo(9.6, 7.4)
      ..lineTo(12.8, 18.4)
      ..lineTo(15.2, 10.4)
      ..lineTo(16.6, 13)
      ..lineTo(21.5, 13),
  );
}
