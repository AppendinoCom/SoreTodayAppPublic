import 'dart:ui';

import '../../../domain/library/muscles.dart';

/// Which way the figure of the recovery map is seen.
enum BodySide { front, back }

/// The box every shape of the figure is drawn in.
const bodyFigureSize = Size(100, 220);

/// One muscle of the figure: the corners of its outline on the figure's
/// right half, rounded off when drawn. [isPaired] muscles are drawn again
/// mirrored on the left; the others lie on the middle line and list
/// their whole outline.
class MuscleShape {
  const MuscleShape(this.muscle, this.corners, {this.isPaired = true});

  final String muscle;
  final List<Offset> corners;
  final bool isPaired;
}

/// The parts of the body under the muscles, as one half each.
const bodyOutline = <List<Offset>>[
  // Trunk, from the neck down the right side to the crotch.
  [
    Offset(50, 25),
    Offset(55.5, 26),
    Offset(57, 30),
    Offset(67, 33.5),
    Offset(77, 36),
    Offset(80.5, 43),
    Offset(79, 53),
    Offset(68.5, 58),
    Offset(67.5, 72),
    Offset(65.5, 86),
    Offset(67, 98),
    Offset(70, 110),
    Offset(60, 114),
    Offset(50, 114),
  ],
  // Arm with the hand.
  [
    Offset(72, 40),
    Offset(80, 41.5),
    Offset(82, 60),
    Offset(81.5, 78),
    Offset(85.5, 95),
    Offset(87, 110),
    Offset(87, 120),
    Offset(84, 126),
    Offset(80.5, 124),
    Offset(79, 112),
    Offset(74.5, 96),
    Offset(71.5, 78),
    Offset(70.5, 60),
  ],
  // Leg with the foot.
  [
    Offset(50.6, 106),
    Offset(70, 105),
    Offset(70.5, 126),
    Offset(68, 150),
    Offset(68, 166),
    Offset(67, 186),
    Offset(63.5, 203),
    Offset(67, 211),
    Offset(63, 215),
    Offset(55.5, 214.5),
    Offset(54.5, 204),
    Offset(55.5, 186),
    Offset(54, 166),
    Offset(54, 150),
    Offset(51.2, 128),
  ],
];

/// The head: centre and radii.
const bodyHead = Rect.fromLTRB(41.6, 2, 58.4, 23);

const _forearm = MuscleShape(Muscle.forearms, [
  Offset(73.5, 80),
  Offset(80.5, 80),
  Offset(84, 94),
  Offset(85.5, 108),
  Offset(81, 110.5),
  Offset(76.5, 96),
]);

const _sideDelt = MuscleShape(Muscle.sideDelts, [
  Offset(74.2, 37),
  Offset(79, 40.5),
  Offset(80, 49),
  Offset(76.6, 52.5),
  Offset(76.2, 44),
]);

/// The muscles seen from the front.
const frontMuscles = <MuscleShape>[
  MuscleShape(Muscle.neck, [
    Offset(46.4, 24),
    Offset(53.6, 24),
    Offset(53.2, 31),
    Offset(46.8, 31),
  ], isPaired: false),
  MuscleShape(Muscle.traps, [
    Offset(54.6, 27),
    Offset(57.2, 28.4),
    Offset(65.5, 33.4),
    Offset(58, 34.6),
    Offset(54.4, 32.4),
  ]),
  MuscleShape(Muscle.frontDelts, [
    Offset(65.4, 35.4),
    Offset(72.6, 36.4),
    Offset(74.8, 44),
    Offset(75.2, 51.6),
    Offset(69.4, 50),
    Offset(66, 43.4),
  ]),
  _sideDelt,
  MuscleShape(Muscle.chest, [
    Offset(51, 37),
    Offset(63.6, 36.2),
    Offset(65.4, 45),
    Offset(67.4, 52.4),
    Offset(59, 56.6),
    Offset(51, 54.6),
  ]),
  MuscleShape(Muscle.biceps, [
    Offset(72.4, 53.4),
    Offset(79, 54.4),
    Offset(80.6, 66),
    Offset(79, 77),
    Offset(73.6, 76.6),
    Offset(71.8, 64),
  ]),
  _forearm,
  MuscleShape(Muscle.serratus, [
    Offset(60.6, 58.6),
    Offset(66.6, 56),
    Offset(66.8, 65),
    Offset(63, 68.6),
  ]),
  MuscleShape(Muscle.abs, [
    Offset(44, 58),
    Offset(56, 58),
    Offset(57.4, 76),
    Offset(55.6, 94),
    Offset(50, 101),
    Offset(44.4, 94),
    Offset(42.6, 76),
  ], isPaired: false),
  MuscleShape(Muscle.obliques, [
    Offset(59, 61),
    Offset(62.4, 70.6),
    Offset(65, 80),
    Offset(64.6, 92),
    Offset(58.4, 97),
    Offset(59.2, 78),
  ]),
  MuscleShape(Muscle.hipFlexors, [
    Offset(52, 102.4),
    Offset(57.4, 99.6),
    Offset(62.6, 96.6),
    Offset(60.4, 104.6),
    Offset(54, 108.6),
  ]),
  MuscleShape(Muscle.abductors, [
    Offset(64.6, 97),
    Offset(68.6, 101),
    Offset(69.6, 113),
    Offset(65.8, 112.4),
    Offset(63.4, 104),
  ]),
  MuscleShape(Muscle.adductors, [
    Offset(51.4, 110),
    Offset(55.4, 110.6),
    Offset(54.4, 128),
    Offset(52.6, 140),
    Offset(51.4, 126),
  ]),
  MuscleShape(Muscle.quads, [
    Offset(57.4, 108.4),
    Offset(64, 115),
    Offset(69, 117),
    Offset(69.6, 133),
    Offset(66.6, 150),
    Offset(58.4, 153),
    Offset(55, 142),
    Offset(55.8, 124),
  ]),
  MuscleShape(Muscle.calves, [
    Offset(56.4, 162),
    Offset(63.4, 160.4),
    Offset(66.6, 172),
    Offset(64.6, 192),
    Offset(59.6, 198),
    Offset(56.2, 180),
  ]),
];

/// The muscles seen from the back.
const backMuscles = <MuscleShape>[
  MuscleShape(Muscle.neck, [
    Offset(46.4, 23),
    Offset(53.6, 23),
    Offset(53.4, 28.4),
    Offset(46.6, 28.4),
  ], isPaired: false),
  MuscleShape(Muscle.traps, [
    Offset(50, 28.6),
    Offset(56.6, 30.6),
    Offset(66.4, 35),
    Offset(57.6, 42),
    Offset(54, 56),
    Offset(50, 65),
    Offset(46, 56),
    Offset(42.4, 42),
    Offset(33.6, 35),
    Offset(43.4, 30.6),
  ], isPaired: false),
  MuscleShape(Muscle.rearDelts, [
    Offset(66.4, 36.8),
    Offset(73.4, 36.6),
    Offset(75.4, 43.6),
    Offset(72.4, 51),
    Offset(66.6, 46.6),
  ]),
  _sideDelt,
  MuscleShape(Muscle.midBack, [
    Offset(58.6, 44.6),
    Offset(65.4, 48.4),
    Offset(66.6, 56),
    Offset(58.6, 62.4),
    Offset(55.6, 57),
  ]),
  MuscleShape(Muscle.lats, [
    Offset(59, 64.4),
    Offset(67, 58.4),
    Offset(67.4, 71),
    Offset(64.6, 84),
    Offset(57.6, 89.6),
    Offset(53.6, 80),
    Offset(54.6, 66.6),
  ]),
  MuscleShape(Muscle.lowerBack, [
    Offset(50, 68.6),
    Offset(52.6, 72),
    Offset(55.6, 91),
    Offset(54, 98),
    Offset(50, 100),
    Offset(46, 98),
    Offset(44.4, 91),
    Offset(47.4, 72),
  ], isPaired: false),
  MuscleShape(Muscle.obliques, [
    Offset(58.6, 92),
    Offset(64.8, 86.6),
    Offset(65.2, 95.4),
    Offset(58.4, 98),
  ]),
  MuscleShape(Muscle.triceps, [
    Offset(72.4, 53.4),
    Offset(79, 54.4),
    Offset(80.6, 66),
    Offset(79, 77),
    Offset(73.6, 76.6),
    Offset(71.8, 64),
  ]),
  _forearm,
  MuscleShape(Muscle.glutes, [
    Offset(51, 101.4),
    Offset(60, 99.4),
    Offset(67.6, 104),
    Offset(69.2, 116),
    Offset(60, 122),
    Offset(51, 119.6),
  ]),
  MuscleShape(Muscle.hamstrings, [
    Offset(52.4, 124),
    Offset(60, 125.4),
    Offset(69.2, 120),
    Offset(69.6, 134),
    Offset(66.6, 152),
    Offset(58.4, 154),
    Offset(54, 142),
  ]),
  MuscleShape(Muscle.calves, [
    Offset(55.6, 158.4),
    Offset(62, 156.4),
    Offset(67.4, 166),
    Offset(66.4, 180),
    Offset(62.4, 194),
    Offset(58.2, 198),
    Offset(55.4, 178),
  ]),
];

List<MuscleShape> musclesOf(BodySide side) => switch (side) {
  BodySide.front => frontMuscles,
  BodySide.back => backMuscles,
};
