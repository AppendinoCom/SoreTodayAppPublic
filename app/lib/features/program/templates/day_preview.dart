import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/routine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../plan_text.dart';
import '../routines/routine_sheet.dart';

/// A day or a routine of a ready-made plan: its name, its size, its
/// exercises and, right of the name, what can be done with it.
class DayPreview extends StatelessWidget {
  const DayPreview({
    required this.day,
    required this.exercises,
    this.action,
    super.key,
  });

  final Routine day;
  final Map<String, Exercise> exercises;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.plan(day.name),
                      style: AppText.cardTitle.copyWith(color: c.tx),
                    ),
                    Text(
                      describeDay(l10n, day),
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
              if (action case final action?) ...[
                const SizedBox(width: 12),
                action,
              ],
            ],
          ),
        ),
        SlotList(routine: day, exercises: exercises),
      ],
    );
  }
}
