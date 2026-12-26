import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../domain/health/health_store.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import 'guide_actions.dart';
import 'guide_logic.dart';
import 'guide_pages.dart';
import '../../common/glass/glass.dart';

/// The Wellness guide on a page of its own, from the *New: Wellness* card
/// on Today and from Profile → Wellness.
class WellnessGuideScreen extends StatelessWidget {
  const WellnessGuideScreen({super.key});

  @override
  Widget build(BuildContext context) => PageScaffold(
    body: SafeArea(child: WellnessGuide(onExit: () => context.pop())),
  );
}

/// The short Wellness guide (docs/WELLNESS.md §10.2): what you get, the
/// health store, the morning check-in, and where it all lives. Part of the
/// first start and on a page of its own. [onExit] runs after *Not now* or
/// the last page; [onBackOut] when Back is pressed on the first page.
class WellnessGuide extends ConsumerStatefulWidget {
  const WellnessGuide({required this.onExit, this.onBackOut, super.key});

  final VoidCallback onExit;
  final VoidCallback? onBackOut;

  @override
  ConsumerState<WellnessGuide> createState() => _WellnessGuideState();
}

class _WellnessGuideState extends ConsumerState<WellnessGuide> {
  GuideFlow? _flow;
  var _busy = false;

  GuideActions get _actions => ref.read(guideActionsProvider);

  @override
  Widget build(BuildContext context) {
    final availability = ref.watch(healthAvailabilityProvider);
    if (!availability.hasValue && !availability.hasError) {
      return const SizedBox.expand();
    }
    final flow = _flow ??= GuideFlow(
      canConnect: availability.value == HealthAvailability.available,
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(flow);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GuideTopBar(
            flow: flow,
            onBack: () => _back(flow),
            onSkip: flow.isDone ? null : () => _skip(flow),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(key: ValueKey(flow.page), child: _page(flow)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _page(GuideFlow flow) => switch (flow.page) {
    GuidePage.whatYouGet => WhatYouGetPage(
      busy: _busy,
      onTurnOn: () => _run(() async {
        await _actions.turnOn();
        _go(flow.next());
      }),
      onNotNow: _notNow,
    ),
    GuidePage.connect => ConnectPage(
      busy: _busy,
      onConnect: () => _run(() => _connect(flow)),
      onSkip: () => _go(flow.afterConnect(connected: false)),
    ),
    GuidePage.checkIn => CheckInPage(
      busy: _busy,
      onTurnOn: () => _run(() async {
        await _actions.checkIn(on: true);
        _go(flow.afterCheckIn(on: true));
      }),
      onSkip: () => _go(flow.afterCheckIn(on: false)),
    ),
    GuidePage.done => DonePage(
      flow: flow,
      onContinue: () => _run(() async {
        await _actions.seen();
        widget.onExit();
      }),
    ),
  };

  void _go(GuideFlow flow) {
    if (mounted) setState(() => _flow = flow);
  }

  Future<void> _run(Future<void> Function() step) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await step();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect(GuideFlow flow) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final denied = l10n.healthDenied(healthStoreName(l10n));
    final connected = await _actions.connect();
    if (!connected) notices.error(denied);
    _go(flow.afterConnect(connected: connected));
  }

  Future<void> _notNow() async {
    await _actions.seen();
    widget.onExit();
  }

  void _skip(GuideFlow flow) => switch (flow.page) {
    GuidePage.whatYouGet => _notNow(),
    GuidePage.connect => _go(flow.afterConnect(connected: false)),
    GuidePage.checkIn => _go(flow.afterCheckIn(on: false)),
    GuidePage.done => null,
  };

  void _back(GuideFlow flow) {
    if (flow.isFirst) {
      (widget.onBackOut ?? widget.onExit)();
      return;
    }
    _go(flow.back());
  }
}

/// Back, how far along the guide, and Skip.
class GuideTopBar extends StatelessWidget {
  const GuideTopBar({
    required this.flow,
    required this.onBack,
    required this.onSkip,
    super.key,
  });

  final GuideFlow flow;
  final VoidCallback onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final onSkip = this.onSkip;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('wg_back'),
            tooltip: l10n.obBack,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label: l10n.obProgress(flow.position, flow.count),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: LinearProgressIndicator(
                  value: flow.position / flow.count,
                  minHeight: 6,
                  color: c.ac,
                  backgroundColor: c.bd,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Kept in place on the last page so the bar does not move.
          Opacity(
            opacity: onSkip == null ? 0 : 1,
            child: TextButton(
              key: const ValueKey('wg_skip'),
              onPressed: onSkip,
              child: Text(l10n.obSkip),
            ),
          ),
        ],
      ),
    );
  }
}
