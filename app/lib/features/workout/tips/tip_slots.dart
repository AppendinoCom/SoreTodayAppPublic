import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/workout_sheet/sheet_tips.dart';
import '../plates/plates_button.dart';
import '../set_row_slots.dart';
import 'tip_line.dart';

/// What goes under a set row. Only the set to do next of a workout that
/// is being done gets anything: its weight tip, and the button of the
/// plates calculator beside it. Each of the two decides for itself whether
/// it has something to show (the lifter's settings, the exercise).
final setRowSlotsProvider = Provider<SetRowSlots>(
  (ref) => const SetRowSlots(tip: _tip, plates: _plates),
);

bool _isUp(SetRowContext row) =>
    row.workoutId != null &&
    row.fill != null &&
    isNextLine(row.sheet, row.line);

Widget? _tip(BuildContext context, SetRowContext row) =>
    _isUp(row) ? SetTipLine(row: row) : null;

Widget? _plates(BuildContext context, SetRowContext row) =>
    _isUp(row) ? PlatesButton(row: row) : null;
