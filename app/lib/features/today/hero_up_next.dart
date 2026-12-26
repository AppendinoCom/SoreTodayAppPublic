import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../domain/today/today_outlook.dart';
import '../../l10n/generated/app_localizations.dart';
import 'hero_frame.dart';
import 'today_actions.dart';
import 'today_text.dart';

/// What comes after today, as one row at the foot of the hero: a tap opens
/// the program's day, or the week.
class HeroUpNext extends StatelessWidget {
  const HeroUpNext({required this.next, super.key});

  final NextUp next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = programDayOf(next.session);
    return UpNextRow(
      when: l10n.thUpNext(nextWhenText(l10n, next)),
      what: upcomingTitle(l10n, next.session),
      onTap: () => context.push(
        day == null ? plannedWeekRoute : programDayRoute(day.week, day.dayId),
      ),
    );
  }
}
