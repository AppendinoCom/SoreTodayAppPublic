import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import '../wellness/wellness.dart' show FirstMorningRows, GuidePageFrame;
import 'onboarding_controller.dart';

/// O7: what fills in, and when, so an empty first Today does not read as
/// broken (docs/APP_FOCUS.md 2.3). *Open Today* ends the first start.
class ReadyStep extends ConsumerWidget {
  const ReadyStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return GuidePageFrame(
      title: l10n.obReadyTitle,
      body: l10n.obReadyBody,
      primary: l10n.obOpenToday,
      primaryKey: 'ob_open_today',
      onPrimary: () async {
        final router = GoRouter.of(context);
        await ref.read(onboardingControllerProvider.notifier).finish();
        router.go(todayRoute);
      },
      note: l10n.wgWhere,
      children: const [
        StatsCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: FirstMorningRows(),
        ),
      ],
    );
  }
}
