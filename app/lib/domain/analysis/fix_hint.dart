import 'movement_pattern.dart';

/// What would fix a finding, typed so that a screen, a share page or a
/// generator can each say or do it in its own way.
sealed class FixHint {
  const FixHint();
}

/// Add about [sets] weekly sets for [muscle].
class AddMuscleSets extends FixHint {
  const AddMuscleSets(this.muscle, this.sets);

  final String muscle;
  final int sets;
}

/// Take about [sets] weekly sets away from [muscle].
class RemoveMuscleSets extends FixHint {
  const RemoveMuscleSets(this.muscle, this.sets);

  final String muscle;
  final int sets;
}

/// Train [muscle] on at least [days] days a week, splitting its sets.
class SpreadMuscle extends FixHint {
  const SpreadMuscle(this.muscle, this.days);

  final String muscle;
  final int days;
}

/// Move [sets] sets of [muscle] from day [dayId] to another day.
class MoveSetsToAnotherDay extends FixHint {
  const MoveSetsToAnotherDay(this.muscle, this.dayId, this.sets);

  final String muscle;
  final String dayId;
  final int sets;
}

/// Put a rest day or a day for other muscles between [firstDayId] and
/// [nextDayId], which both train [muscle] hard.
class SpaceDaysApart extends FixHint {
  const SpaceDaysApart(this.muscle, this.firstDayId, this.nextDayId);

  final String muscle;
  final String firstDayId;
  final String nextDayId;
}

/// Add an exercise of [pattern].
class AddPattern extends FixHint {
  const AddPattern(this.pattern);

  final MovementPattern pattern;
}

/// Add about [sets] weekly sets on [side] of a balance.
class AddBalanceSets extends FixHint {
  const AddBalanceSets(this.side, this.sets);

  final BalanceSide side;
  final int sets;
}

/// Plan some sets in [band].
class AddRepBand extends FixHint {
  const AddRepBand(this.band);

  final RepBand band;
}

/// Trim about [sets] work sets from day [dayId].
class TrimSets extends FixHint {
  const TrimSets(this.dayId, this.sets);

  final String dayId;
  final int sets;
}

/// Trim about [minutes] minutes from day [dayId]: fewer sets or shorter
/// rests.
class TrimMinutes extends FixHint {
  const TrimMinutes(this.dayId, this.minutes);

  final String dayId;
  final int minutes;
}

/// Add [lift] to the plan.
class AddKeyLift extends FixHint {
  const AddKeyLift(this.lift);

  final KeyLift lift;
}

/// Bring [exerciseId], the plan's [lift], up to about [sets] sets a week.
class AddKeyLiftSets extends FixHint {
  const AddKeyLiftSets(this.lift, this.exerciseId, this.sets);

  final KeyLift lift;
  final String exerciseId;
  final int sets;
}

/// Train [exerciseId], the plan's [lift], on [days] days a week.
class AddKeyLiftDays extends FixHint {
  const AddKeyLiftDays(this.lift, this.exerciseId, this.days);

  final KeyLift lift;
  final String exerciseId;
  final int days;
}

/// Give the plan a progression rule, or weeks that ask for a little more.
class AddProgression extends FixHint {
  const AddProgression();
}

/// Plan a lighter week about every [everyWeeks] weeks.
class AddDeloadWeek extends FixHint {
  const AddDeloadWeek(this.everyWeeks);

  final int everyWeeks;
}

/// Make deload week [weekNumber] lighter: fewer sets or an easier effort.
class LightenDeload extends FixHint {
  const LightenDeload(this.weekNumber);

  final int weekNumber;
}

/// Give the working sets an effort target (reps in reserve).
class SetEffortTargets extends FixHint {
  const SetEffortTargets();
}

/// How heavy a set is, by its target reps.
enum RepBand {
  /// Five reps or fewer.
  heavy,

  /// Six to twelve.
  moderate,

  /// Thirteen and more.
  light,
}
