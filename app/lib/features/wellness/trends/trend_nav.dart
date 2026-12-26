import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../wellness_providers.dart';

/// Opens the detail page at [route] for [day] (today by default): the
/// Readiness, Sleep, Strain and marker pages show the day the Wellness
/// tab shows, so it is set first.
void pushForDay(
  BuildContext context,
  WidgetRef ref,
  String route, {
  CalendarDay? day,
}) {
  ref
      .read(wellnessDayChoiceProvider.notifier)
      .select(day ?? ref.read(wellnessTodayProvider));
  context.push(route);
}

/// Opens the Day page of [day] (W2); back on the trends, the detail pages
/// show today again.
Future<void> openWellnessDay(
  BuildContext context,
  WidgetRef ref,
  CalendarDay day,
) async {
  final choice = ref.read(wellnessDayChoiceProvider.notifier);
  final today = ref.read(wellnessTodayProvider);
  choice.select(day);
  await context.push(wellnessDayRoute(day));
  choice.select(today);
}
