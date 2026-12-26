import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/today/today_hero_state.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'day_summary_provider.dart';
import 'day_summary_view.dart';
import 'hero_frame.dart';
import 'hero_up_next.dart';
import 'today_text.dart';

/// Today is done: every session finished today with its numbers, a tap
/// from its detail, the day's total and records, then what comes next.
/// No filled button: nothing is left to do.
class DoneHero extends ConsumerWidget {
  const DoneHero({required this.state, super.key});

  final HeroDone state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final summary = ref.watch(todaySummaryProvider);
    final count = summary.isEmpty ? state.done.length : summary.sessions.length;
    final title = count == 1
        ? sessionName(l10n, state.done.firstOrNull?.title ?? '')
        : l10n.dsSessions(count);
    return HeroFrame(
      name: state.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroHeading(
            eyebrow: l10n.tsDoneTitle,
            eyebrowColor: c.gr,
            title: title,
            tile: IconTile(Icons.check_rounded, color: c.gr, tint: c.grl),
          ),
          if (!summary.isEmpty) ...[
            const SizedBox(height: 8),
            DaySummaryList(summary: summary),
          ],
          if (state.next case final next?) HeroUpNext(next: next),
        ],
      ),
    );
  }
}
