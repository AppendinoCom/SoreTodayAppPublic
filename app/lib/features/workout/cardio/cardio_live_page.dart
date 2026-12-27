import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/cardio/cardio_plan.dart';
import '../../../domain/cardio/live_phase.dart';
import '../../../domain/cardio/live_session.dart';
import '../../../domain/cardio/phase_cues.dart';
import '../../../domain/cardio/segment_clock.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/watch/watch_live.dart';
import '../../../domain/cardio/cardio_segment.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cardio/cardio.dart';
import '../../common/keep_screen_awake.dart';
import '../../common/notice/notice.dart';
import '../../heart_rate/strap_provider.dart';
import '../../settings/heart_zones_provider.dart';
import '../devices/devices_button.dart';
import '../watch/watch_live_view.dart';
import '../workout_controller.dart';
import 'cardio_live_details.dart';
import 'cardio_live_now.dart';
import 'cardio_live_timeline.dart';
import 'phase_banner.dart';
import 'cardio_live_pill.dart';
import 'cardio_live_zones.dart';
import 'live_heart.dart';
import '../../common/glass/glass.dart';

/// The live cardio session full screen, as pages swiped sideways: for a
/// session of several phases first the phase on and the heart rate
/// together ([CardioLiveNow]), then the whole session as a timeline, and
/// distance and pace; for one of a single phase (or before a session of
/// several started) the heart rate and the distance. Floating at the
/// bottom of every page a capsule with Pause, the session's time and
/// Finish. A change of phase shows as a banner over the pages
/// ([PhaseBanner]). Readable from a metre; the screen stays on.
///
/// Any cardio exercise opens here: one without a session timer of its own
/// runs as one open segment ([liveSegmentsOf]) and is logged on the
/// workout card when finished.
///
/// The time is the session's one clock (`segmentClocksProvider`), the same
/// the watch shows; Pause and Finish here reach the watch with the next
/// state.
class CardioLivePage extends ConsumerStatefulWidget {
  const CardioLivePage({
    required this.workoutId,
    required this.sheetKey,
    super.key,
  });

  final String workoutId;
  final String sheetKey;

  @override
  ConsumerState<CardioLivePage> createState() => _CardioLivePageState();
}

class _CardioLivePageState extends ConsumerState<CardioLivePage> {
  Timer? _ticker;
  late final PageController _pages;
  int _page = 0;
  PhaseCueWatch _phases = const PhaseCueWatch();

  /// The phase a change moved on to, shown as the banner until [_bannerUntil].
  PhaseChanged? _banner;
  DateTime? _bannerUntil;

  String get _key => '${widget.workoutId}/${widget.sheetKey}';

  @override
  void initState() {
    super.initState();
    _pages = PageController();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// Counts the second just gone for the phone's own zone time.
  void _tick() {
    if (!mounted) return;
    final segments = _segments();
    final clock = segments == null
        ? null
        : ref.read(segmentClocksProvider.notifier).of(_key, segments);
    ref
        .read(liveZoneTrackersProvider.notifier)
        .add(
          _key,
          liveHeartReading(ref)?.bpm,
          ref.read(clockProvider)(),
          zones: ref.read(liveHeartZonesProvider),
          isPaused: clock == null || !clock.isRunning,
        );
    if (clock != null) _followPhases(clock);
    setState(() {});
  }

  /// Puts up the banner on a change of phase, when phase cues are on.
  void _followPhases(SegmentClock clock) {
    final now = ref.read(clockProvider)();
    final step = _phases.step(clock, now);
    _phases = step.watch;
    final prefs = ref.read(prefsProvider).value ?? const AppPrefs();
    for (final cue in step.cues) {
      if (cue is PhaseChanged && prefs.phaseCues) {
        _banner = cue;
        _bannerUntil = now.add(PhaseBanner.shown);
      }
    }
    if (_bannerUntil case final until? when !now.isBefore(until)) {
      _banner = null;
      _bannerUntil = null;
    }
  }

  List<CardioSegment>? _segments() {
    final view = ref.read(workoutProvider(widget.workoutId)).value;
    final sheet = view?.sheets.where((s) => s.key == widget.sheetKey);
    if (sheet == null || sheet.isEmpty) return null;
    return liveSegmentsOf([
      for (final line in sheet.first.lines)
        if (!line.isExtra) line.planned,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(workoutProvider(widget.workoutId)).value;
    ref.watch(segmentClocksProvider);
    final segments = _segments();
    final clock = segments == null
        ? null
        : ref.read(segmentClocksProvider.notifier).of(_key, segments);
    final sheet = view?.sheets.where((s) => s.key == widget.sheetKey);
    final name = sheet == null || sheet.isEmpty
        ? l10n.watchLiveTitle
        : view!.exercises[sheet.first.exerciseId]?.name ?? '';
    final now = ref.read(clockProvider)();
    final watchLive = ref.watch(watchLiveProvider).value;
    final live =
        watchLive != null &&
            watchLive.workoutId == widget.workoutId &&
            watchLive.isFreshAt(now)
        ? watchLive
        : null;
    final controls = segments == null
        ? null
        : SessionControls(ref, _key, segments);
    final bottom = MediaQuery.paddingOf(context).bottom;
    // The pill and its dots grow with the text size; the pages keep clear.
    final grown = MediaQuery.textScalerOf(context).scale(46) - 46;
    final inset = CardioLivePill.reserve + 20 + grown;
    final pages = _pagesOf(
      segments: segments,
      clock: clock,
      live: live,
      now: now,
      controls: controls,
      bottomInset: inset + bottom,
    );
    return KeepScreenAwake(
      child: PageScaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: Text(name),
          centerTitle: true,
          actions: [
            if (view != null && !view.isFinished)
              DevicesButton(
                workoutId: widget.workoutId,
                startedAt: view.workout.startedAt,
              ),
          ],
        ),
        body: Builder(
          // Below the scaffold: its context knows the room the bars take.
          builder: (context) => Stack(
            children: [
              // The pages fill the screen and hardly scroll: they start
              // under the header rather than beneath it.
              Positioned.fill(
                top: MediaQuery.paddingOf(context).top,
                child: PageView(
                  controller: _pages,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: pages,
                ),
              ),
              if (_banner case final banner?)
                Positioned.fill(
                  top: MediaQuery.paddingOf(context).top,
                  bottom: inset + bottom,
                  child: PhaseBanner(
                    key: ValueKey('banner_${banner.index}'),
                    segment: segments![banner.index],
                    isRunWalk: isRunWalkPlan(segments),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: bottom + 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PageDots(page: _page, count: pages.length),
                    const SizedBox(height: 10),
                    CardioLivePill(
                      clock: clock,
                      live: live,
                      now: now,
                      controls: controls,
                      onFinished: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Starts the phase on over, with Undo: one tap must not lose half an
  /// hour of a phase.
  void _restartPhase(SessionControls controls) {
    final undoTime = controls.restart();
    final undoHeart = ref.read(strapProvider.notifier).restartTally();
    // Not `undo`: that one is for things removed and shows a bin.
    Notices.of(context).show(
      AppLocalizations.of(context).cardioPhaseRestarted,
      action: NoticeAction(
        onPressed: () {
          undoTime();
          undoHeart();
        },
      ),
    );
  }

  /// The pages: the phase with the heart, the timeline and the distance
  /// for a session of several phases; the heart and the distance for one.
  List<Widget> _pagesOf({
    required List<CardioSegment>? segments,
    required SegmentClock? clock,
    required WatchLive? live,
    required DateTime now,
    required SessionControls? controls,
    required double bottomInset,
  }) {
    final hasPhases = (segments?.length ?? 0) > 1;
    final phase = livePhaseOf(clock, now);
    final canNext = controls != null && clock != null && clock.isRunning;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final heart = CardioLiveZones(
      sessionKey: _key,
      live: live,
      bottomInset: bottomInset,
      clock: clock,
      now: now,
    );
    final details = CardioLiveDetails(
      live: live,
      clock: clock,
      now: now,
      controls: hasPhases ? null : controls,
      showSegment: !hasPhases,
      bottomInset: bottomInset,
    );
    if (!hasPhases || phase == null) return [heart, details];
    return [
      CardioLiveNow(
        sessionKey: _key,
        phase: phase,
        clock: clock,
        now: now,
        live: live,
        bottomInset: bottomInset,
        showCountdown: prefs.phaseCues,
        onNext: canNext ? controls.next : null,
        onRestart: controls != null && (clock?.isStarted ?? false)
            ? () => _restartPhase(controls)
            : null,
      ),
      CardioLiveTimeline(
        phase: phase,
        segments: segments!,
        bottomInset: bottomInset,
      ),
      details,
    ];
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.page, required this.count});

  final int page;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++)
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == page ? context.c.tx : context.c.li,
          ),
        ),
    ],
  );
}
