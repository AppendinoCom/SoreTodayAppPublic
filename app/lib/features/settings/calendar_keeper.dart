import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/calendar/lifter_calendar.dart';
import '../history/history_log_view.dart';

/// Keeps the synced calendar settings (`calendar.*`) in step with this
/// phone's time zone and first day of the week, so the server's weeks match
/// the app's. Writes only what changed, when the app starts, its locale
/// changes or it comes back to the front.
class CalendarKeeper extends ConsumerStatefulWidget {
  const CalendarKeeper({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<CalendarKeeper> createState() => _CalendarKeeperState();
}

class _CalendarKeeperState extends ConsumerState<CalendarKeeper>
    with WidgetsBindingObserver {
  int? _firstWeekday;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _firstWeekday = firstWeekdayOf(context);
    unawaited(_keep());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_keep());
  }

  Future<void> _keep() async {
    final first = _firstWeekday;
    if (first == null) return;
    final settings = ref.read(settingsRepositoryProvider);
    final stored = await settings.all();
    for (final MapEntry(:key, :value) in calendarSettings(
      DateTime.now(),
      first,
    ).entries) {
      if (stored[key] != value) await settings.put(key, value);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
