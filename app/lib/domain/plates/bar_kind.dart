import '../settings/app_prefs.dart';

/// What the plates of an exercise go on.
enum BarKind {
  /// The lifter's barbell ([PlatesConfig.barWeight]).
  barbell,

  /// A plate-loaded dumbbell handle; the weight is that of one dumbbell.
  dumbbell,

  /// The lifter's second bar ([PlatesConfig.otherBarWeight]).
  otherBar,
  ezBar,
  smithMachine,
  trapBar,

  /// No bar at all: the plates are the whole weight, on a single stack
  /// (a dip belt, a loading pin).
  none;

  /// The empty weight in kilograms. The first three come from the lifter's
  /// settings; the rest are the fixed weights the old app used.
  double weightIn(PlatesConfig config) => switch (this) {
    barbell => config.barWeight.toDouble(),
    dumbbell => config.dumbbellHandleWeight.toDouble(),
    otherBar => config.otherBarWeight.toDouble(),
    ezBar => 10,
    smithMachine => 20,
    trapBar => 25,
    none => 0,
  };

  /// How many places the plates are split between evenly.
  int get sides => this == none ? 1 : 2;
}

/// Guesses the bar of an exercise from its name (and its equipment tags,
/// when it has any), the way the old app did. `null` means plates make no
/// sense for it (cables, machines, bodyweight) and the calculator is hidden.
///
/// An exercise nothing is known about counts as a barbell exercise. One
/// with equipment tags does so only when they name a barbell: the old app
/// knew names alone, and a kettlebell swing would otherwise get a 20 kg bar.
BarKind? detectBarKind(
  String exerciseName, {
  List<String> equipment = const [],
}) {
  // Hyphens read as spaces, so `trap-bar` (a tag) and `Trap Bar` (a name)
  // are the same words.
  final text = [
    exerciseName,
    ...equipment,
  ].join(' ').toLowerCase().replaceAll('-', ' ');
  bool has(List<String> words) => words.any(text.contains);
  // Before the machines: the old app hid the calculator for anything
  // called "Smith machine", so its Smith bar was never offered.
  if (text.contains('smith')) return BarKind.smithMachine;
  if (has(_noPlates)) return null;
  if (has(const ['ez bar', 'preacher curl'])) return BarKind.ezBar;
  if (has(const ['trap bar', 'hex bar'])) return BarKind.trapBar;
  if (has(_dumbbell) || _dumbbellShort.hasMatch(text)) return BarKind.dumbbell;
  return equipment.isEmpty || equipment.contains('barbell')
      ? BarKind.barbell
      : null;
}

final _dumbbellShort = RegExp(r'(^|\s)db(\s|$)');

const _dumbbell = [
  'dumbbell',
  'hammer curl',
  'concentration',
  'lateral raise',
  'front raise',
  'rear delt',
];

const _noPlates = [
  'cable',
  'machine',
  'pec deck',
  'leg press',
  'leg curl',
  'leg extension',
  'pulldown',
  'hip abduction',
  'hyperextension',
  'roman chair',
  'pull up',
  'pullup',
  'chin up',
  'chinup',
  'dip',
  'push up',
  'pushup',
  'bodyweight',
  'band',
  'kettlebell',
  'medicine ball',
  'stability ball',
  'swiss ball',
  'bosu',
  'foam roller',
  'ab wheel',
  'rope',
  'plank',
  'vacuum',
  'dead hang',
];
