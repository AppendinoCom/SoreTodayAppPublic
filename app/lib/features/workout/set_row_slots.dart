import 'package:flutter/widgets.dart';

import '../../domain/model/exercise.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/workout_sheet.dart';

/// Values to put into the fields of a set row, as if the lifter typed
/// them. What is `null` leaves its field alone.
class SetFill {
  const SetFill({this.weight, this.reps, this.seconds});

  /// The load in kilograms.
  final num? weight;
  final int? reps;

  /// The time, for an exercise logged by time.
  final int? seconds;
}

/// What a set row knows when it asks for its add-ons.
class SetRowContext {
  const SetRowContext({
    required this.sheet,
    required this.line,
    required this.unit,
    this.workoutId,
    this.exercise,
    this.weight,
    this.enteredWeight,
    this.fill,
  });

  final ExerciseSheet sheet;
  final SetLine line;
  final Exercise? exercise;
  final WeightUnit unit;

  /// The workout the row is logged in; `null` where a row is only shown.
  final String? workoutId;

  /// The load on the row in kilograms: what is logged or typed, otherwise
  /// what the row suggests. `null` when there is none.
  final num? weight;

  /// The load the lifter typed or logged, in kilograms; `null` while the
  /// field is empty, whatever the row suggests.
  final num? enteredWeight;

  /// Puts values into the row's fields. `null` on a row that cannot be
  /// changed (a finished workout).
  final ValueChanged<SetFill>? fill;
}

typedef SetRowSlot = Widget? Function(BuildContext context, SetRowContext row);

/// The two places of a set row filled in from outside the row: a line of
/// advice under it and a button beside that line.
///
/// - [tip]: one line under the set (a weight or rep tip); return `null`
///   for no tip.
/// - [plates]: a small button at the end of that line (the plates
///   calculator); return `null` to show none.
///
/// `setRowSlotsProvider` (in `tips/tip_slots.dart`) says what goes there;
/// a test that wants bare rows overrides it with `const SetRowSlots()`.
class SetRowSlots {
  const SetRowSlots({this.tip, this.plates});

  final SetRowSlot? tip;
  final SetRowSlot? plates;
}
