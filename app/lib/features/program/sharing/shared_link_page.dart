import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/plan_share_service.dart';
import '../../../data/providers.dart';
import '../../../data/sharing/shared_plan_reader.dart';
import '../../../data/sharing/sharing_providers.dart';
import '../../../domain/export/share_link.dart';
import '../../../domain/export/shared_plan.dart';
import '../../../domain/site_links.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../coaching/coaching.dart';
import '../../common/exercise_video.dart' show openLinkProvider;
import '../../common/glass/glass.dart';
import '../../common/notice/notice.dart';
import '../../settings/settings_widgets.dart';

/// The plan behind [ShareLink], read without an account. Never retried on
/// its own: Riverpod would keep the page loading through every retry, and
/// the page has Try again.
final sharedPlanProvider = FutureProvider.autoDispose
    .family<SharedPlan, ShareLink>(
      (ref, link) => ref.watch(sharedPlanReaderProvider)(link),
      retry: (retryCount, error) => null,
    );

/// A plan someone shared, opened from a link: its days and exercises, and
/// adding it next to the lifter's plans (ADR 0004).
class SharedLinkPage extends ConsumerWidget {
  const SharedLinkPage({required this.link, super.key});

  /// `null` for an address that is not a link to a shared plan.
  final ShareLink? link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final link = this.link;
    final AsyncValue<SharedPlan> plan = link == null
        ? AsyncError(
            const SharedLinkFailure(SharedLinkProblem.gone),
            StackTrace.empty,
          )
        : ref.watch(sharedPlanProvider(link));
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.sharedPlanTitle)),
      body: Builder(
        builder: (context) => ListView(
          key: const ValueKey('shared_link_page'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32).underBars(context),
          children: switch (plan) {
            AsyncData(:final value) => [
              ..._plan(context, ref, value),
              if (link != null) _ReportPlan(link: link),
            ],
            AsyncError(:final error) => [
              Text(
                _problemText(l10n, error),
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: link == null
                    ? null
                    : () => ref.invalidate(sharedPlanProvider(link)),
                child: Text(l10n.sharedPlanRetry),
              ),
            ],
            _ => [
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2, color: c.ac),
                ),
              ),
            ],
          },
        ),
      ),
    );
  }

  List<Widget> _plan(BuildContext context, WidgetRef ref, SharedPlan shared) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final managed = watchPlanManager(ref) != null;
    final meta = [
      if (shared.isProgram) l10n.myLinksProgram else l10n.myLinksRoutines,
      if (shared.isProgram && shared.weeks > 0)
        l10n.sharedPlanWeeks(shared.weeks),
      if (!shared.isProgram) l10n.shareRoutineCount(shared.days.length),
      if (shared.author case final author?) l10n.sharedPlanBy(author),
    ].join(' · ');
    return [
      Text(shared.name, style: AppText.screenTitle.copyWith(color: c.tx)),
      const SizedBox(height: 6),
      Text(meta, style: AppText.secondary.copyWith(color: c.mu)),
      const SizedBox(height: 18),
      if (managed)
        Text(
          l10n.sharedPlanManaged,
          style: AppText.bodySm.copyWith(color: c.mu),
        )
      else ...[
        FilledButton.icon(
          key: const ValueKey('shared_plan_add'),
          onPressed: () => _add(context, ref, shared),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.sharedPlanAdd),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.sharedPlanAddBody,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ],
      const SizedBox(height: 20),
      for (final day in shared.days)
        SettingsGroup(
          label: l10n.plan(day.name),
          children: [
            for (final exercise in day.exercises)
              SettingsTile(icon: Icons.fitness_center_rounded, title: exercise),
          ],
        ),
    ];
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    SharedPlan shared,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final router = GoRouter.of(context);
    try {
      final result = await ref
          .read(planShareServiceProvider)
          .merge(shared.plan, at: ref.read(clockProvider)());
      ref.read(dataEpochProvider.notifier).bump();
      notices.show(l10n.shareImported(result.added, result.updated));
      router.go(shared.isProgram ? programLibraryRoute : routinesRoute);
    } on Exception {
      notices.error(l10n.shareReadFailed);
    }
  }
}

/// Opens an e-mail about the plan at [link]; a phone without a mail app
/// says the address instead.
class _ReportPlan extends ConsumerWidget {
  const _ReportPlan({required this.link});

  final ShareLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const ValueKey('shared_plan_report'),
        onPressed: () async {
          final notices = Notices.of(context);
          final open = ref.read(openLinkProvider);
          final opened = await open(SiteLinks.reportPlan(link.page))
              .onError((_, _) => false);
          if (opened) return;
          notices.info(l10n.sharedPlanReportByHand(SiteLinks.contactEmail));
        },
        icon: const Icon(Icons.flag_outlined, size: 18),
        label: Text(l10n.sharedPlanReport),
      ),
    );
  }
}

String _problemText(AppLocalizations l10n, Object error) => switch (error) {
  SharedLinkFailure(problem: SharedLinkProblem.gone) => l10n.sharedPlanGone,
  SharedLinkFailure(problem: SharedLinkProblem.unsupported) =>
    l10n.sharedPlanUnsupported,
  _ => l10n.sharedPlanUnreachable,
};
