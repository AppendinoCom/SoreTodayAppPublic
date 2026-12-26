import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/model/workout.dart';
import '../../domain/workout_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/plan_texts_delegate.dart';
import '../common/formatting.dart';
import 'tips/weekly_progress_pill.dart';
import 'workout_view.dart';

/// The plan's cue for the exercise in two lines; a tap shows all of it.
class CoachingCue extends StatefulWidget {
  const CoachingCue({required this.note, super.key});

  final String note;

  @override
  State<CoachingCue> createState() => _CoachingCueState();
}

class _CoachingCueState extends State<CoachingCue> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    if (widget.note.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _isOpen = !_isOpen),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 2),
        child: Text(
          AppLocalizations.of(context).plan(widget.note),
          maxLines: _isOpen ? null : 2,
          overflow: _isOpen ? null : TextOverflow.ellipsis,
          style: AppText.secondary.copyWith(color: context.c.mu),
        ),
      ),
    );
  }
}

/// The lifter's first note on the exercise (in their order) in a line; a
/// tap shows them all.
class OwnNoteLine extends StatelessWidget {
  const OwnNoteLine({required this.note, required this.onTap, super.key});

  final ExerciseNote note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      child: Material(
        color: c.pul,
        borderRadius: BorderRadius.circular(AppRadii.field),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
            child: Row(
              children: [
                Icon(Icons.sticky_note_2_outlined, size: 16, color: c.pu),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySm.copyWith(color: c.tx),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: c.pu),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// When the exercise was done last, and beside it how this week's load
/// compares with last week's once that is known.
class LastTimeLine extends StatelessWidget {
  const LastTimeLine({
    required this.workoutId,
    required this.sheet,
    required this.view,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              lastTimeText(l10n, sheet, view),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: context.c.mu),
            ),
          ),
          WeeklyProgressPill(workoutId: workoutId, sheet: sheet),
        ],
      ),
    );
  }
}

/// `Last time · 3 Dec · week 2`, or that this is the first time.
String lastTimeText(
  AppLocalizations l10n,
  ExerciseSheet sheet,
  WorkoutView view,
) {
  final previous = sheet.previous;
  if (previous == null) return l10n.firstTime;
  final date = formatDay(previous.at, l10n.localeName);
  final position = previous.position;
  // A plain set of routines has no weeks to name.
  final isPlain =
      position?.programId == view.program?.id &&
      (view.program?.weeks.isEmpty ?? false);
  final week = isPlain ? null : position?.weekNumber;
  return week == null ? l10n.lastTime(date) : l10n.lastTimeAt(date, week);
}
