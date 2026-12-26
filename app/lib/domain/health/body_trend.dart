import '../week_plan/calendar_day.dart';
import 'health_body.dart';

/// How far back the body's trends look (body fat, lean mass, fat mass):
/// the change is the change of these last days, never since the first
/// reading ever.
const bodyTrendDays = 90;

/// The trend of a body value over the last [bodyTrendDays] up to today:
/// the latest value, its change since the first value of the span, and the
/// values of the span for a small chart.
class BodyTrend {
  const BodyTrend({
    required this.latest,
    required this.first,
    required this.values,
    required this.isRecent,
  });

  final BodyValue latest;

  /// The first value of the span; the change is measured from it.
  final BodyValue first;
  final List<double> values;

  /// Whether [latest] lies in the span. When not, the span is empty: the
  /// latest value is shown with its day, and there is no change.
  final bool isRecent;

  /// `null` with fewer than two values in the span.
  double? get change => values.length < 2 ? null : latest.value - first.value;
}

/// [BodyTrend] of [series] (oldest first); `null` without any value. A
/// value before the span still shows as the latest, with no change, so an
/// old reading is not hidden and never compared across years.
BodyTrend? bodyTrend(
  List<BodyValue> series, {
  required CalendarDay today,
  int days = bodyTrendDays,
}) {
  final latest = series.lastOrNull;
  if (latest == null) return null;
  final from = today.addDays(-days);
  final span = [
    for (final value in series)
      if (value.day.compareTo(from) >= 0) value,
  ];
  if (span.isEmpty) {
    return BodyTrend(
      latest: latest,
      first: latest,
      values: [latest.value],
      isRecent: false,
    );
  }
  return BodyTrend(
    latest: latest,
    first: span.first,
    values: [for (final value in span) value.value],
    isRecent: true,
  );
}
