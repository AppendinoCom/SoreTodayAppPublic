import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/workout_providers.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/live_records.dart';
import '../../l10n/generated/app_localizations.dart';
import 'workout_controller.dart';
import '../common/stats/stats_format.dart';

typedef _BestKey = ({String workoutId, DateTime startedAt, String exercises});

/// The heaviest weight of each exercise before this workout.
final _bestBeforeProvider = FutureProvider.autoDispose
    .family<Map<String, num>, _BestKey>(
      (ref, key) => ref
          .read(workoutSessionRepositoryProvider)
          .bestWeights(
            key.exercises.split('\n').toSet(),
            before: key.startedAt,
            exceptWorkoutId: key.workoutId,
          ),
    );

/// The sets of the workout that are a weight record so far, by
/// [liveRecordKey]; `null` until the earlier bests are read.
final liveRecordsProvider = Provider.autoDispose
    .family<Map<String, LiveRecord>?, String>((ref, workoutId) {
      final workout = ref.watch(workoutProvider(workoutId)).value?.workout;
      if (workout == null) return null;
      final ids = {for (final e in workout.exercises) e.exerciseId}.toList()
        ..sort();
      final best = ref.watch(
        _bestBeforeProvider((
          workoutId: workoutId,
          startedAt: workout.startedAt,
          exercises: ids.join('\n'),
        )),
      );
      final known = best.value;
      return known == null ? null : liveRecords(workout, known);
    });

/// The records of a workout already told: the ones it held when it opened
/// and every one since. A reload in between (a sync renews the workout and
/// the records read `null` for a moment) neither hides a new record nor
/// tells an old one again.
class SeenRecords {
  Set<String>? _keys;

  /// The records of [now] not seen before, in its order.
  List<LiveRecord> fresh(Map<String, LiveRecord>? now) {
    if (now == null) return const [];
    final keys = _keys;
    _keys = {...?keys, ...now.keys};
    if (keys == null) return const [];
    return [
      for (final MapEntry(:key, :value) in now.entries)
        if (!keys.contains(key)) value,
    ];
  }
}

/// Says "New record" the moment a set beats the lifter's best: only for a
/// set logged now, never for records the workout held when it opened. It
/// shows under the title bar for a few seconds and lets every tap through,
/// so it never covers the next set (a notice at the bottom would).
class LiveRecordBanner extends ConsumerStatefulWidget {
  const LiveRecordBanner({
    required this.workoutId,
    required this.child,
    super.key,
  });

  final String workoutId;
  final Widget child;

  @override
  ConsumerState<LiveRecordBanner> createState() => _LiveRecordBannerState();
}

class _LiveRecordBannerState extends ConsumerState<LiveRecordBanner> {
  static const _shownFor = Duration(seconds: 4);

  String? _text;
  Timer? _timer;
  final _seen = SeenRecords();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show(LiveRecord record) {
    final view = ref.read(workoutProvider(widget.workoutId)).value;
    final l10n = AppLocalizations.of(context);
    final unit = (ref.read(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final text = l10n.liveRecordNotice(
      view?.exercises[record.exerciseId]?.name ?? l10n.liveRecordExercise,
      formatWeight(record.set.weight!, unit, l10n.localeName),
    );
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    );
    _timer?.cancel();
    _timer = Timer(_shownFor, () {
      if (mounted) setState(() => _text = null);
    });
    setState(() => _text = text);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(liveRecordsProvider(widget.workoutId), (_, now) {
      final fresh = _seen.fresh(now);
      if (fresh.isNotEmpty) _show(fresh.last);
    });
    final text = _text;
    final c = context.c;
    final safe = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: safe.top + kToolbarHeight + 12,
          left: safe.left + 16,
          right: safe.right + 16,
          child: IgnorePointer(
            // Above the screen's Scaffold: without a Material the text
            // would get Flutter's yellow "no Material" underline.
            child: Material(
              type: MaterialType.transparency,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: text == null
                    ? const SizedBox.shrink()
                    : Center(
                        key: ValueKey(text),
                        child: Container(
                          key: const ValueKey('live_record_banner'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.aml,
                            borderRadius: BorderRadius.circular(
                              AppRadii.option,
                            ),
                            border: Border.all(
                              color: c.am.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.emoji_events_rounded,
                                size: 18,
                                color: c.am,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  text,
                                  style: AppText.bodySm.copyWith(
                                    color: c.tx,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
