/// One pulse of a haptic pattern: how long after the previous one it
/// comes and how strong it is.
typedef HapticPulse = ({int afterMs, HapticStrength strength});

enum HapticStrength { light, heavy, long }

/// The change of phase on the phone: two hard knocks and a long buzz,
/// unlike anything else the app plays (the rest timer's end is one buzz
/// and one knock), so it is told apart in a pocket or on an armband.
const List<HapticPulse> phaseChangePattern = [
  (afterMs: 0, strength: HapticStrength.heavy),
  (afterMs: 140, strength: HapticStrength.heavy),
  (afterMs: 140, strength: HapticStrength.heavy),
  (afterMs: 220, strength: HapticStrength.long),
];

/// A second of the countdown to the next phase: one light tap.
const List<HapticPulse> phaseCountdownPattern = [
  (afterMs: 0, strength: HapticStrength.light),
];
