import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/workout_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import 'exercise_actions.dart';
import 'exercise_card_body.dart';
import 'exercise_card_header.dart';
import 'workout_controller.dart';

export 'exercise_card_header.dart' show SupersetPlace;

/// One exercise of a workout as a card of the accordion: closed it shows
/// the name, the plan and "x/y sets"; open, everything to train it.
/// Swiping the card offers the same actions as its menu.
class ExerciseCard extends ConsumerWidget {
  const ExerciseCard({
    required this.workoutId,
    required this.sheet,
    required this.view,
    required this.number,
    this.supersetPlace,
    this.onOpened,
    this.staysOpen = false,
    super.key,
  });

  final String workoutId;
  final ExerciseSheet sheet;
  final WorkoutView view;

  /// The exercise's place in the workout, from 1.
  final int number;
  final SupersetPlace? supersetPlace;

  /// The card has finished opening: the moment to bring it into view.
  final VoidCallback? onOpened;

  /// The card has a pane to itself: it is open and its header does not
  /// close it.
  final bool staysOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final isOpen = staysOpen || view.openKey == sheet.key;
    final controller = ref.read(workoutProvider(workoutId).notifier);
    void run(ExerciseAction action) => runExerciseAction(
      context,
      ref,
      workoutId: workoutId,
      sheet: sheet,
      action: action,
    );
    final border = isOpen
        ? c.ac
        : sheet.isComplete || sheet.isEndedEarly
        ? c.gr.withValues(alpha: 0.45)
        : sheet.isSkipped
        ? c.am.withValues(alpha: 0.45)
        : c.bd;
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: border, width: isOpen ? 1.5 : 1),
        boxShadow: context.shadows.card,
      ),
      child: Column(
        children: [
          ExerciseCardHeader(
            sheet: sheet,
            view: view,
            number: number,
            isOpen: isOpen,
            supersetPlace: supersetPlace,
            onToggle: () => staysOpen
                ? controller.open(sheet.key)
                : controller.toggle(sheet.key),
            onOpenExercise: () => context.push(exerciseRoute(sheet.exerciseId)),
            onAction: view.isReadOnly ? null : run,
          ),
          _OpeningSize(
            isOpen: isOpen,
            onOpened: onOpened,
            child: isOpen
                ? ExerciseCardBody(
                    workoutId: workoutId,
                    sheet: sheet,
                    view: view,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
    if (view.isReadOnly) return card;
    final actions = exerciseActionsOf(view, sheet);
    List<Widget> pane(Iterable<ExerciseAction> shown) => [
      for (final action in shown)
        if (actions.contains(action))
          _SwipeAction(
            sheet: sheet,
            view: view,
            action: action,
            onTap: () => run(action),
          ),
    ];
    final start = pane(const [ExerciseAction.swap, ExerciseAction.note]);
    final end = pane(const [
      ExerciseAction.video,
      ExerciseAction.skip,
      ExerciseAction.reset,
      ExerciseAction.remove,
    ]);
    return Slidable(
      key: ValueKey('slide-${sheet.key}'),
      groupTag: workoutId,
      startActionPane: start.isEmpty
          ? null
          : ActionPane(
              motion: const BehindMotion(),
              extentRatio: 0.2 * start.length,
              children: start,
            ),
      endActionPane: end.isEmpty
          ? null
          : ActionPane(
              motion: const BehindMotion(),
              extentRatio: 0.2 * end.length,
              children: end,
            ),
      child: card,
    );
  }
}

/// The card's body growing and shrinking. [onOpened] runs once the card
/// has finished opening, and only then: the body also changes size when a
/// set is added, removed, ticked or unfolded, and bringing the card into
/// view then would scroll the list out from under the lifter's finger.
class _OpeningSize extends StatefulWidget {
  const _OpeningSize({
    required this.isOpen,
    required this.onOpened,
    required this.child,
  });

  final bool isOpen;
  final VoidCallback? onOpened;
  final Widget child;

  @override
  State<_OpeningSize> createState() => _OpeningSizeState();
}

class _OpeningSizeState extends State<_OpeningSize> {
  /// The card went from closed to open and has not finished growing.
  bool _isOpening = false;

  @override
  void didUpdateWidget(_OpeningSize old) {
    super.didUpdateWidget(old);
    if (widget.isOpen != old.isOpen) _isOpening = widget.isOpen;
  }

  void _ended() {
    if (!_isOpening) return;
    _isOpening = false;
    widget.onOpened?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      onEnd: _ended,
      child: widget.child,
    );
  }
}

/// One action behind a swiped card: a tinted tile with a symbol and a word.
class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    required this.sheet,
    required this.view,
    required this.action,
    required this.onTap,
  });

  final ExerciseSheet sheet;
  final WorkoutView view;
  final ExerciseAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final color = action.color(c);
    return CustomSlidableAction(
      onPressed: (_) => onTap(),
      backgroundColor: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 76),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(action.icon, color: color, size: 24),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                action.shortLabel(l10n, view, sheet),
                maxLines: 1,
                style: AppText.tab.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
