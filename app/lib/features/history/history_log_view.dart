import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/history_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/stats/consistency.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'history_calendar_view.dart';
import 'history_model.dart';
import 'history_workouts_view.dart';
import '../common/glass/glass.dart';

/// Whether the history under Progress shows a calendar of training days
/// instead of the list of workouts.
final historyCalendarProvider = NotifierProvider<HistoryCalendar, bool>(
  HistoryCalendar.new,
);

class HistoryCalendar extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// The first day of the lifter's week, as `DateTime` numbers it.
int firstWeekdayOf(BuildContext context) {
  // Sunday is 0 for MaterialLocalizations and 7 for DateTime.
  final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return firstDay == 0 ? DateTime.sunday : firstDay;
}

/// How regularly the lifter trained, from their whole log.
Consistency consistencyOfLog(
  BuildContext context,
  WidgetRef ref,
  List<HistoryEntry> entries,
) => consistencyOf(
  [for (final entry in entries) entry.workout],
  now: ref.watch(clockProvider)(),
  firstWeekday: firstWeekdayOf(context),
);

/// The log of past training, under Progress → History: the workouts by month,
/// or a calendar of training days.
class HistoryLogView extends ConsumerWidget {
  const HistoryLogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(historyEntriesProvider)
        .when(
          data: (entries) => entries.isEmpty
              ? const HistoryEmpty()
              : _log(context, ref, entries),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.loadFailed),
                TextButton(
                  onPressed: () => ref.invalidate(trainingLogProvider),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        );
  }

  Widget _log(BuildContext context, WidgetRef ref, List<HistoryEntry> entries) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    if (ref.watch(historyCalendarProvider)) {
      return HistoryCalendarView(
        entries: entries,
        now: ref.watch(clockProvider)(),
        unit: prefs.weightUnit,
      );
    }
    return HistoryWorkoutsView(
      entries: entries,
      consistency: consistencyOfLog(context, ref, entries),
      unit: prefs.weightUnit,
    );
  }
}

/// Nothing trained yet: what will show here, and the way to bring a
/// history from another app.
class HistoryEmpty extends StatelessWidget {
  const HistoryEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.zero.underBars(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmptyHint(
              icon: Icons.history_rounded,
              title: l10n.histEmptyTitle,
              body: l10n.histEmptyBody,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: OutlinedButton.icon(
                key: const ValueKey('hist_empty_import'),
                onPressed: () => context.push(importSourcesRoute),
                icon: const Icon(Icons.move_to_inbox_rounded, size: 20),
                label: Text(l10n.histEmptyImport),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
