/// The equipment vocabulary: the ids an exercise carries in `equipment`
/// and a gym lists as what it has. The ids are stable; the app translates
/// them when it shows them.
///
/// An exercise lists everything it needs: a pull-up needs
/// [bodyweight] and a [pullUpBar]. The first entry is the one the
/// exercise is known by.
abstract final class Equipment {
  static const bodyweight = 'bodyweight';
  static const barbell = 'barbell';
  static const dumbbell = 'dumbbell';
  static const kettlebell = 'kettlebell';
  static const ezBar = 'ez-bar';
  static const trapBar = 'trap-bar';
  static const cable = 'cable';

  /// A plate-loaded or selectorised machine with a fixed path.
  static const machine = 'machine';
  static const smithMachine = 'smith-machine';

  /// A sled on rails: leg press, hack squat.
  static const sledMachine = 'sled-machine';
  static const band = 'band';
  static const pullUpBar = 'pull-up-bar';
  static const dipStation = 'dip-station';
  static const bench = 'bench';

  /// A plate, a belt or a vest that makes a bodyweight exercise heavier.
  static const addedWeight = 'added-weight';
  static const stabilityBall = 'stability-ball';
  static const medicineBall = 'medicine-ball';
  static const bosu = 'bosu';
  static const foamRoller = 'foam-roller';
  static const abWheel = 'ab-wheel';
  static const rope = 'rope';

  /// A bike, a treadmill, an elliptical, a ski or a stair machine.
  static const cardioMachine = 'cardio-machine';
  static const other = 'other';

  /// Every id, in the order a form or a filter offers them.
  static const all = [
    bodyweight,
    barbell,
    dumbbell,
    kettlebell,
    ezBar,
    trapBar,
    cable,
    machine,
    smithMachine,
    sledMachine,
    band,
    pullUpBar,
    dipStation,
    bench,
    addedWeight,
    stabilityBall,
    medicineBall,
    bosu,
    foamRoller,
    abWheel,
    rope,
    cardioMachine,
    other,
  ];

  static bool isKnown(String id) => all.contains(id);
}
