import 'dart:async';

import 'package:flutter/gestures.dart' show kLongPressTimeout, kTouchSlop;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/slot.dart';
import '../../../domain/plan/edit/superset_edit.dart';
import '../../../domain/plan/slot_summary.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/choices/action_sheet.dart';
import '../../common/effort_text.dart';
import '../../common/exercise_media/exercise_thumbnail.dart';
import '../../common/reorder_parts.dart';
import '../plan_percent.dart';
import '../plan_text.dart';
import 'editor_tile.dart';
import '../../../domain/plan/without_effort.dart';
import '../../common/effort_shown.dart';

/// What the menu of a whole superset does.
enum SupersetAction { sets, add, group, unlink, remove }

/// What the menu of one exercise inside a superset does.
enum MemberAction { sets, replace, editExercise, takeOut, remove }

/// A superset of the day being edited: one card with its exercises in
/// the order they are done. The card's handle drags the whole superset;
/// the exercises inside have handles of their own and are put in order
/// within it. A tap on the card's head edits the rounds of all of them.
///
/// Held to be dragged, the card folds to one line ([isCompact], asked for
/// through [onHold]): the list's reordering only works out where an item
/// goes past shorter ones when it is about as tall as they are, so a
/// tall superset would not get above the row over it.
class SupersetCard extends ConsumerWidget {
  const SupersetCard({
    required this.index,
    required this.members,
    required this.exercises,
    required this.nameOf,
    required this.canGroup,
    required this.onAction,
    required this.onMember,
    required this.onReorder,
    this.isCompact = false,
    this.onHold,
    super.key,
  });

  /// Folded to its head and the names of its exercises, while held.
  final bool isCompact;

  /// The card is held (`true`) to be dragged, or let go (`false`).
  final ValueChanged<bool>? onHold;

  /// Where the card stands in the day's list.
  final int index;
  final List<Slot> members;
  final Map<String, Exercise> exercises;
  final String Function(Slot slot) nameOf;

  /// There is an exercise below the superset to take into it.
  final bool canGroup;
  final ValueChanged<SupersetAction> onAction;
  final void Function(Slot slot, MemberAction action) onMember;

  /// An exercise moved from place [from] to place [to] within the card.
  final void Function(int from, int to) onReorder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.cardSm);
    return Dismissible(
      key: ValueKey('swipe.superset.${members.first.id}'),
      direction: DismissDirection.endToStart,
      background: const SwipeAwayBackground(),
      onDismissed: (_) => onAction(SupersetAction.remove),
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.pu.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Head(
              index: index,
              members: members,
              canGroup: canGroup,
              onAction: onAction,
              onHold: onHold,
              names: isCompact
                  ? [for (final slot in members) nameOf(slot)].join(' · ')
                  : null,
            ),
            if (!isCompact) ...[
              Divider(height: 1, color: c.divider),
              _members(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _members() => ReorderableListView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    buildDefaultDragHandles: false,
    itemCount: members.length,
    onReorderStart: feelPickUp,
    proxyDecorator: liftDraggedRow,
    onReorderItem: onReorder,
    itemBuilder: (context, i) {
      final slot = members[i];
      return _MemberRow(
        key: ValueKey('member.${slot.id}'),
        index: i,
        slot: slot,
        name: nameOf(slot),
        exercise: exercises[slot.exerciseId],
        isLast: i == members.length - 1,
        onAction: (action) => onMember(slot, action),
      );
    },
  );
}

/// The head of the card: its handle, `Superset`, the rounds and the rest,
/// and the menu of the whole superset.
class _Head extends StatelessWidget {
  const _Head({
    required this.index,
    required this.members,
    required this.canGroup,
    required this.onAction,
    required this.onHold,
    required this.names,
  });

  final int index;
  final List<Slot> members;
  final bool canGroup;
  final ValueChanged<SupersetAction> onAction;
  final ValueChanged<bool>? onHold;

  /// The exercises in one line, in place of the rounds while folded.
  final String? names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final rest = supersetRoundRest(members);
    final detail = [
      l10n.editSupersetRounds(supersetRoundCount(members)),
      if (rest != null) l10n.editSupersetRest(formatRest(l10n, rest)),
    ].join(' · ');
    final hold = onHold;
    return InkWell(
      key: Key('superset_head_${members.first.id}'),
      onTap: () => onAction(SupersetAction.sets),
      child: Row(
        children: [
          _Hold(
            onHold: hold,
            delay: Duration.zero,
            child: ReorderHandle(index: index, height: 56),
          ),
          Expanded(
            child: _Hold(
              onHold: hold,
              // Folds just before the long press picks the card up.
              delay: kLongPressTimeout - const Duration(milliseconds: 150),
              child: LongPressToReorder(
                index: index,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded, size: 18, color: c.pu),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.supersetGroupLabel,
                              style: AppText.cardTitleSm.copyWith(
                                color: c.pu,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              names ?? detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(color: c.mu),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ActionSheetButton<SupersetAction>(
            tooltip: l10n.editSupersetOptions,
            onSelected: onAction,
            actions: () => [
              SheetAction(
                value: SupersetAction.sets,
                icon: Icons.tune_rounded,
                label: l10n.editSets,
              ),
              SheetAction(
                value: SupersetAction.add,
                icon: Icons.add_rounded,
                label: l10n.editSupersetAdd,
              ),
              if (canGroup)
                SheetAction(
                  value: SupersetAction.group,
                  icon: Icons.link_rounded,
                  label: l10n.editSupersetWithNext,
                ),
              SheetAction(
                value: SupersetAction.unlink,
                icon: Icons.link_off_rounded,
                label: l10n.editSupersetUnlink,
              ),
              SheetAction(
                value: SupersetAction.remove,
                icon: Icons.delete_outline_rounded,
                label: l10n.editSupersetRemove,
                isDestructive: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One exercise inside the card: its own handle, picture, name and sets.
class _MemberRow extends ConsumerWidget {
  const _MemberRow({
    required this.index,
    required this.slot,
    required this.name,
    required this.exercise,
    required this.isLast,
    required this.onAction,
    super.key,
  });

  final int index;
  final Slot slot;
  final String name;
  final Exercise? exercise;
  final bool isLast;
  final ValueChanged<MemberAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final scale = ref.watch(effortScaleProvider);
    final picture = exercise;
    return Material(
      color: c.card,
      child: InkWell(
        onTap: () => onAction(MemberAction.sets),
        child: Column(
          children: [
            Row(
              children: [
                ReorderHandle(index: index, height: 60),
                if (picture != null) ...[
                  ExerciseThumbnail(
                    exercise: picture,
                    width: 40,
                    height: 40,
                    radius: 9,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: LongPressToReorder(
                    index: index,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyLg.copyWith(
                              color: c.tx,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            describeSlot(
                              l10n,
                              SlotSummary.of(
                                effortShown(context, ref)
                                    ? slot
                                    : withoutEffortTargets(slot),
                              ),
                              percent: watchPercentText(ref, l10n, slot),
                              scale: scale,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(color: c.mu),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _menu(l10n),
              ],
            ),
            if (!isLast) Divider(height: 1, indent: 48, color: c.divider),
          ],
        ),
      ),
    );
  }

  Widget _menu(AppLocalizations l10n) => ActionSheetButton<MemberAction>(
    tooltip: l10n.editExerciseOptions,
    onSelected: onAction,
    actions: () => [
      SheetAction(
        value: MemberAction.sets,
        icon: Icons.tune_rounded,
        label: l10n.editSets,
      ),
      SheetAction(
        value: MemberAction.replace,
        icon: Icons.swap_horiz_rounded,
        label: l10n.editReplaceExercise,
      ),
      if (exercise?.canEdit ?? false)
        SheetAction(
          value: MemberAction.editExercise,
          icon: Icons.edit_outlined,
          label: l10n.exEdit,
        ),
      SheetAction(
        value: MemberAction.takeOut,
        icon: Icons.link_off_rounded,
        label: l10n.editLeaveSuperset,
      ),
      SheetAction(
        value: MemberAction.remove,
        icon: Icons.delete_outline_rounded,
        label: l10n.editRemoveExercise,
        isDestructive: true,
      ),
    ],
  );
}

/// Tells [onHold] that the pointer has stayed down on [child] for
/// [delay] without moving away, and when it is lifted again.
class _Hold extends StatefulWidget {
  const _Hold({required this.onHold, required this.delay, required this.child});

  final ValueChanged<bool>? onHold;
  final Duration delay;
  final Widget child;

  @override
  State<_Hold> createState() => _HoldState();
}

class _HoldState extends State<_Hold> {
  Timer? _timer;
  Offset? _down;
  var _isHeld = false;

  void _start(PointerDownEvent event) {
    _down = event.position;
    if (widget.delay == Duration.zero) return _hold();
    _timer = Timer(widget.delay, _hold);
  }

  void _hold() {
    _isHeld = true;
    widget.onHold?.call(true);
  }

  void _move(PointerMoveEvent event) {
    final down = _down;
    if (down != null && (event.position - down).distance > kTouchSlop) {
      _timer?.cancel();
    }
  }

  void _end(PointerEvent _) {
    _timer?.cancel();
    _down = null;
    if (_isHeld) widget.onHold?.call(false);
    _isHeld = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onHold == null) return widget.child;
    return Listener(
      onPointerDown: _start,
      onPointerMove: _move,
      onPointerUp: _end,
      onPointerCancel: _end,
      child: widget.child,
    );
  }
}
