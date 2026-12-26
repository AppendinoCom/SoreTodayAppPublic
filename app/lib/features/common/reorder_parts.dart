import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// The rows of a list the lifter puts in order: exercises of a day or a
/// routine, days of a program, exercises of a workout.
///
/// Every such list works the same way. The handle on the left drags its
/// row at once; a long press anywhere else on the row picks it up too.
/// Picking a row up is felt where the phone can, and the row is lifted
/// above the others while it moves. The list scrolls when the row is held
/// near its top or bottom edge (the reorderable lists do that on their
/// own as long as they are the list that scrolls).

/// The smallest side of a handle: a thumb needs 44 points, a little more
/// makes it easy.
const double reorderHandleSize = 48;

/// The handle a row is dragged by, without waiting.
class ReorderHandle extends StatelessWidget {
  const ReorderHandle({
    required this.index,
    this.height = reorderHandleSize,
    super.key,
  });

  /// Where the row stands in its reorderable list.
  final int index;

  /// How tall the handle is; never less than [reorderHandleSize].
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReorderableDragStartListener(
      index: index,
      child: Semantics(
        label: l10n.editDragHandle,
        child: SizedBox(
          width: reorderHandleSize,
          height: height < reorderHandleSize ? reorderHandleSize : height,
          child: Icon(Icons.drag_indicator_rounded, color: context.c.mu),
        ),
      ),
    );
  }
}

/// A part of a row that picks the row up after a long press. A quick
/// touch still taps and a move still scrolls or swipes. The whole area it
/// is given counts, not only the words in it.
class LongPressToReorder extends StatelessWidget {
  const LongPressToReorder({
    required this.index,
    required this.child,
    super.key,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => ReorderableDelayedDragStartListener(
    index: index,
    // Without a paint of its own, the blank part of the row is not hit.
    child: ColoredBox(color: Colors.transparent, child: child),
  );
}

/// For `onReorderStart`: the row the lifter picked up is felt.
void feelPickUp(int index) => HapticFeedback.mediumImpact();

/// For `proxyDecorator`: the row being dragged floats above the others.
Widget liftDraggedRow(Widget child, int index, Animation<double> animation) =>
    AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(animation.value);
        return Transform.scale(
          scale: lerpDouble(1, 1.02, t),
          child: Material(
            color: Colors.transparent,
            elevation: lerpDouble(0, 8, t)!,
            shadowColor: context.c.tx.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadii.cardSm),
            child: child,
          ),
        );
      },
    );
