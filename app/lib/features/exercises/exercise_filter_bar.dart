import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/gym/gym.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/filter_button.dart';
import 'exercise_filter_sheet.dart';
import 'exercise_filter_text.dart';
import 'exercise_list_logic.dart';

/// The filters of an exercise list in one row, for a `PinnedFilterBar`:
/// the search field with a Filter button beside it (its badge counts the
/// filters that are on, so the bar tells them while pinned). The button
/// opens the filter sheet: muscle, equipment, which exercises, and the
/// gym. [ExerciseFilterSummary] spells out the filters under it.
class ExerciseFilterBar extends StatelessWidget {
  const ExerciseFilterBar({
    required this.filter,
    required this.index,
    required this.onChanged,
    required this.search,
    this.gym,
    super.key,
  });

  final ExerciseFilter filter;
  final ExerciseIndex index;
  final ValueChanged<ExerciseFilter> onChanged;

  /// The search field, before the button.
  final Widget search;

  /// The gym the lifter trains at; with one, the sheet has a switch to
  /// keep the list to its equipment.
  final Gym? gym;

  Future<void> _open(BuildContext context) async {
    final picked = await showExerciseFilterSheet(
      context,
      filter: filter,
      index: index,
      gym: gym,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: search),
      const SizedBox(width: 8),
      FilterButton(
        key: const Key('exercise_filter_button'),
        count: activeFilterCount(filter),
        onTap: () => _open(context),
      ),
    ],
  );
}

/// The filters of an exercise list that are on, in one line with Clear,
/// under the pinned [ExerciseFilterBar]; nothing while none is on.
class ExerciseFilterSummary extends StatelessWidget {
  const ExerciseFilterSummary({
    required this.filter,
    required this.onChanged,
    super.key,
  });

  final ExerciseFilter filter;
  final ValueChanged<ExerciseFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final parts = filterParts(AppLocalizations.of(context), filter);
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 16, 0),
      child: FilterSummary(
        parts: parts,
        onClear: () => onChanged(clearedFilter(filter)),
      ),
    );
  }
}

/// A pill that opens a menu: accent fill while something is chosen in it.
class MenuPill extends StatelessWidget {
  const MenuPill({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.maxLabelWidth,
    super.key,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  /// The widest the label may grow before it ends in an ellipsis, so a
  /// long label leaves room for the pills after it. Unbounded without one.
  final double? maxLabelWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final foreground = isActive ? c.onAccent : c.mu;
    return Semantics(
      button: true,
      selected: isActive,
      child: Material(
        color: isActive ? c.ac : c.card,
        shape: StadiumBorder(side: BorderSide(color: isActive ? c.ac : c.bds)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: Center(
              widthFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxLabelWidth ?? double.infinity,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(
                        fontWeight: FontWeight.w600,
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.expand_more_rounded, size: 18, color: foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
