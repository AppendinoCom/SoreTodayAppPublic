import '../week_plan/calendar_day.dart';

/// How far back a chart looks.
enum ChartRange {
  month(1),
  threeMonths(3),
  sixMonths(6),
  year(12),
  all(null);

  const ChartRange(this.months);

  /// Calendar months back from today; `null` for all of it.
  final int? months;

  /// The first day shown when today is [today]; `null` for all of it.
  CalendarDay? firstDay(CalendarDay today) {
    final months = this.months;
    if (months == null) return null;
    final back = CalendarDay(today.year, today.month - months, 1);
    // The same day of that month, or its last day (31 March → 28 Feb).
    final last = CalendarDay(back.year, back.month + 1, 1).addDays(-1);
    return CalendarDay(
      back.year,
      back.month,
      today.day > last.day ? last.day : today.day,
    );
  }

  /// The [items] on or after [firstDay], in their order.
  List<T> pick<T>(
    List<T> items,
    CalendarDay Function(T item) dayOf,
    CalendarDay today,
  ) {
    final first = firstDay(today);
    if (first == null) return items;
    return [
      for (final item in items)
        if (!dayOf(item).isBefore(first)) item,
    ];
  }
}
