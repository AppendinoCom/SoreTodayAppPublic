import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../domain/coaching/client_plan.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../program/run_widgets.dart';
import 'client_plan_parts.dart';
import 'coach_clients_page.dart';

/// One program of a client, read only: its weeks and its days with their
/// exercises; and taking it out of the client's plan.
class ClientProgramPage extends ConsumerWidget {
  const ClientProgramPage({
    required this.clientId,
    required this.programId,
    super.key,
  });

  final String clientId;
  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final item = (clientId: clientId, id: programId);
    final loaded = ref.watch(clientProgramProvider(item));
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<ClientProgram>(('program', item)),
    );
    final program = shown?.value;
    final api = ref.read(clientPlanApiProvider);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(
          program == null ? l10n.clientPrograms : l10n.plan(program.name),
        ),
      ),
      body: Builder(
        builder: (context) => ListView(
          key: const ValueKey('client_program_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: switch (loaded) {
            _ when shown != null => [
              if (shown.offline) ...[
                OfflineNote(empty: program == null),
                const SizedBox(height: 16),
              ],
              if (shown.refreshing) const RefreshingLine(),
              if (program != null) ...[
                Text(
                  l10n.clientProgramShape(program.weeks, program.days.length),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                const SizedBox(height: 12),
                for (final day in program.days) ...[
                  SurfaceCard(
                    child: PlanDayBlock(day: day, title: l10n.plan(day.name)),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!shown.readOnly && api != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    key: const ValueKey('client_program_remove'),
                    style: OutlinedButton.styleFrom(foregroundColor: c.rd),
                    onPressed: () async {
                      final router = GoRouter.of(context);
                      final removed = await confirmRemove(
                        context,
                        ref,
                        clientId: clientId,
                        name: program.name,
                        remove: () => api.deleteProgram(clientId, programId),
                      );
                      if (removed && router.canPop()) router.pop();
                    },
                    child: Text(l10n.clientRemove),
                  ),
                ],
              ],
            ],
            AsyncError() => [
              const SizedBox(height: 80),
              LoadFailed(
                onRetry: () => ref.invalidate(clientProgramProvider(item)),
              ),
            ],
            _ => const [
              SizedBox(height: 80),
              Center(child: CircularProgressIndicator()),
            ],
          },
        ),
      ),
    );
  }
}
