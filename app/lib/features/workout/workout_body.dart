import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../app/theme.dart';
import '../../domain/workout_sheet.dart';
import '../../domain/workout_sheet/sheet_progress.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/layout/two_panes.dart';
import '../common/layout/window_shape.dart';
import '../heart_rate/strap_provider.dart';
import 'exercise_card.dart';
import 'tips/readiness_banner.dart';
import 'watch/watch_live_view.dart';
import 'workout_body_parts.dart';
import 'workout_controller.dart';
import 'workout_exercise_list.dart';
import 'workout_note.dart';
import 'workout_pause.dart';

/// The exercises of a workout, top to bottom, with how far it has come
/// above them and the way out below. A wide window shows the exercise
/// picked beside the list of them.
class WorkoutBody extends ConsumerStatefulWidget {
  const WorkoutBody({
    required this.workoutId,
    required this.view,
    this.showsProgress = true,
    this.header,
    super.key,
  });

  final String workoutId;
  final WorkoutView view;

  /// How far the workout has come stands above the exercises; `false`
  /// where the header of the page says it.
  final bool showsProgress;

  /// The page's header, where it stands at the top of the left pane.
  final Widget? header;

  @override
  ConsumerState<WorkoutBody> createState() => _WorkoutBodyState();
}

class _WorkoutBodyState extends ConsumerState<WorkoutBody> {
  static const _scrollTime = Duration(milliseconds: 220);

  final _cards = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    // A workout picked up again starts at the exercise that is up.
    final open = widget.view.openKey;
    if (open == null) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _reveal(open, Duration.zero),
    );
  }

  /// Brings the card of [key] into view: all of it when it fits, otherwise
  /// its top.
  Future<void> _reveal(String key, [Duration time = _scrollTime]) async {
    final card = _cards[key]?.currentContext;
    if (card == null || !card.mounted) return;
    final height = (card.findRenderObject() as RenderBox?)?.size.height;
    final room = Scrollable.maybeOf(card)?.position.viewportDimension;
    final fits = height != null && room != null && height <= room;
    for (final policy in [
      // A card taller than the screen would be scrolled to its end and
      // back to its top.
      if (fits) ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      if (!card.mounted) return;
      await revealUnderBars(
        card,
        duration: time,
        curve: Curves.easeOut,
        policy: policy,
      );
    }
  }

  Widget _card(
    ExerciseSheet sheet, {
    SupersetPlace? place,
    bool staysOpen = false,
  }) {
    final view = widget.view;
    return ExerciseCard(
      key: _cards.putIfAbsent(sheet.key, GlobalKey.new),
      workoutId: widget.workoutId,
      sheet: sheet,
      view: view,
      number: view.sheets.indexOf(sheet) + 1,
      supersetPlace: place,
      staysOpen: staysOpen,
      onOpened: () => _reveal(sheet.key),
    );
  }

  /// One exercise, or a superset held together. [shown] is the exercise
  /// that is open whatever the lifter closes.
  Widget _block(List<ExerciseSheet> block, {String? shown}) => block.length == 1
      ? _card(block.single, staysOpen: block.single.key == shown)
      : SupersetFrame(
          sheets: block,
          children: [
            for (final (index, sheet) in block.indexed)
              _card(
                sheet,
                place: (position: index + 1, total: block.length),
                staysOpen: sheet.key == shown,
              ),
          ],
        );

  /// What stands above the exercises.
  List<Widget> _above() {
    final view = widget.view;
    return [
      if (widget.showsProgress) ...[
        WorkoutProgressLine(view: view),
        const SizedBox(height: 10),
      ],
      PlanNoteLine(view: view),
      if (view.workout.isPaused && !view.isFinished)
        WorkoutPausedCard(workoutId: widget.workoutId),
      WorkoutNoteLine(workoutId: widget.workoutId, view: view),
      if (view.workout.readiness case final mark? when !view.isFinished)
        ReadinessWorkoutBanner(
          workoutId: widget.workoutId,
          mark: mark,
          change: view.cardioEase,
        ),
      WatchLiveCard(workoutId: widget.workoutId),
    ];
  }

  Widget _nothing() {
    final view = widget.view;
    if (view.isFree && !view.isReadOnly) {
      return EmptyWorkout(workoutId: widget.workoutId);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        AppLocalizations.of(context).workoutEmpty,
        textAlign: TextAlign.center,
        style: AppText.bodyLg.copyWith(color: context.c.mu),
      ),
    );
  }

  /// The ways to change the list and out of the workout. An empty free
  /// workout has one thing to do: add an exercise.
  List<Widget> _below(WindowShape shape) {
    final view = widget.view;
    if (view.sheets.isEmpty && view.isFree) return const [];
    final finish = WorkoutFinish(workoutId: widget.workoutId, view: view);
    if (view.isReadOnly) return [finish];
    final actions = WorkoutListActions(workoutId: widget.workoutId, view: view);
    if (shape == WindowShape.tall && !view.isFinished) {
      return [SideBySide(gap: _gap, start: actions, end: finish)];
    }
    return [actions, const SizedBox(height: 12), finish];
  }

  static const _gap = 12.0;

  Widget _scroll(EdgeInsets padding, List<Widget> children, {Key? key}) =>
      SingleChildScrollView(
        key: key,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding.underBars(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );

  /// The exercises under each other, or on a tall window the closed ones
  /// in two columns.
  Widget _column(WindowShape shape, List<List<ExerciseSheet>> blocks) {
    final view = widget.view;
    final rows = shape == WindowShape.tall
        ? pairedRows(
            blocks,
            isWide: (block) =>
                block.length > 1 || block.single.key == view.openKey,
          )
        : [
            for (final block in blocks) [block],
          ];
    return _scroll(const EdgeInsets.fromLTRB(12, 10, 12, 32), [
      ..._above(),
      if (view.sheets.isEmpty) _nothing(),
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: row.length == 1
              ? _block(row.single)
              : SideBySide(
                  gap: _gap,
                  start: _block(row.first),
                  end: _block(row.last),
                ),
        ),
      ..._below(shape),
    ]);
  }

  /// The list of exercises on the left, the one picked on the right.
  Widget _panes(List<List<ExerciseSheet>> blocks) {
    final view = widget.view;
    final shown = view.openKey ?? view.focusKey ?? view.sheets.first.key;
    final block = blocks.firstWhere(
      (block) => block.any((sheet) => sheet.key == shown),
      orElse: () => blocks.first,
    );
    // Beside its own header the page has no bar above the panes.
    final top = widget.header == null ? 10.0 : 4.0;
    return TwoPanes(
      left: _scroll(EdgeInsets.fromLTRB(16, top, TwoPanes.inner, 32), [
        ?widget.header,
        ..._above(),
        WorkoutExerciseList(view: view, shown: shown, onPick: _open),
        const SizedBox(height: _gap),
        ..._below(WindowShape.wide),
      ]),
      right: _scroll(
        // Another exercise starts at its top.
        key: ValueKey('exercise_pane_${block.first.key}'),
        EdgeInsets.fromLTRB(TwoPanes.inner, top, TwoPanes.inner, 32),
        [_block(block, shown: shown)],
      ),
    );
  }

  void _open(String key) =>
      ref.read(workoutProvider(widget.workoutId).notifier).open(key);

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final blocks = sheetBlocks(view.sheets);
    // Keeps the paired strap connected (and forwarded to the watch) while
    // a workout is open, without rebuilding on every beat.
    if (!view.isFinished) ref.listen(strapProvider, (_, _) {});
    final shape = WindowShape.of(context);
    return SlidableAutoCloseBehavior(
      child: shape == WindowShape.wide && view.sheets.isNotEmpty
          ? _panes(blocks)
          : _column(shape, blocks),
    );
  }
}
