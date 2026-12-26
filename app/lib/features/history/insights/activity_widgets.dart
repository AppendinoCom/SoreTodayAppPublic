import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/stats/activity.dart';
import '../../../domain/stats/activity_year.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'activity_heatmap.dart';

/// The year shown, with the way to the one before and the one after.
class YearSwitcher extends StatelessWidget {
  const YearSwitcher({
    required this.year,
    required this.onOlder,
    required this.onNewer,
    super.key,
  });

  final int year;
  final VoidCallback? onOlder;
  final VoidCallback? onNewer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          key: const Key('activity_older'),
          tooltip: l10n.actOlderYear,
          onPressed: onOlder,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Center(
            child: Text(
              '$year',
              style: AppText.section.copyWith(color: context.c.tx),
            ),
          ),
        ),
        IconButton(
          key: const Key('activity_newer'),
          tooltip: l10n.actNewerYear,
          onPressed: onNewer,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

/// A year of the activity map, weekdays named on the left, the weeks
/// scrolling sideways; it opens on today's week, or on January of a past
/// year.
class YearMap extends StatefulWidget {
  const YearMap({
    required this.data,
    required this.log,
    required this.today,
    required this.selected,
    required this.onDay,
    super.key,
  });

  final ActivityYear data;
  final ActivityLog log;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onDay;

  @override
  State<YearMap> createState() => _YearMapState();
}

class _YearMapState extends State<YearMap> {
  static const _cell = 18.0, _gap = 4.0, _labels = 24.0;
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Scrolled so that today's week sits near the right edge.
  ScrollController _controllerFor(double viewport) {
    if (_scroll case final scroll?) return scroll;
    final weeks = widget.data.weekStarts;
    final column = weeks.lastIndexWhere((w) => !w.isAfter(widget.today));
    final isCurrent = widget.data.year == widget.today.year;
    final todayEnd = (column + 1) * (_cell + _gap) + 2 * (_cell + _gap);
    final offset = isCurrent && column >= 0 ? todayEnd - viewport : 0.0;
    return _scroll = ScrollController(
      initialScrollOffset: offset < 0 ? 0 : offset,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final names = MaterialLocalizations.of(context).narrowWeekdays;
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final map = ActivityHeatmap(
      key: const Key('activity_heatmap'),
      weekStarts: widget.data.weekStarts,
      log: widget.log,
      today: widget.today,
      year: widget.data.year,
      selected: widget.selected,
      onDay: widget.onDay,
      cell: _cell,
      gap: _gap,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _labels,
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Column(
              children: [
                for (var row = 0; row < 7; row++)
                  SizedBox(
                    height: _cell + _gap,
                    // Monday, Wednesday and Friday, whichever day the
                    // week starts on; 0 is Sunday here.
                    child: !const {1, 3, 5}.contains((first + row) % 7)
                        ? null
                        : Text(
                            names[(first + row) % 7],
                            style: AppText.caption.copyWith(color: c.li),
                          ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _controllerFor(constraints.maxWidth),
              child: map,
            ),
          ),
        ),
      ],
    );
  }
}

/// What the shades of the map mean.
class ActivityLegend extends StatelessWidget {
  const ActivityLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final style = AppText.caption.copyWith(color: c.mu);
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.actLegendHint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 8),
        Text(l10n.actLegendFewer, style: style),
        const SizedBox(width: 4),
        for (var level = 0; level < activityLevels; level++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: activityColor(c, level),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 4),
        Text(l10n.actLegendMore, style: style),
      ],
    );
  }
}
