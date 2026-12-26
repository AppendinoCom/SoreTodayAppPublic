import '../../domain/health/health_store.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../health/health_log.dart';
import 'wellness_reader.dart';
import 'wellness_repository.dart';

/// Days read back when wellness access is first given.
const wellnessBackfillDays = 90;

/// Days read again on every health sync: a ring or a watch often syncs
/// late.
const wellnessRefreshDays = 3;

/// Days read from the store at a time. A watch's heart rate of 90 days is
/// large; a week at a time keeps each read bounded.
const wellnessChunkDays = 7;

/// Keeps the stored wellness days current (docs/WELLNESS.md §1.4) while
/// Wellness is on ([wellnessOn]), the health integration is on and the
/// lifter was asked for the sleep and heart data: the first time [wellnessBackfillDays] days, then the
/// last [wellnessRefreshDays]. A day is written only when it changed;
/// older days stay as stored, and turning the integration off keeps them.
/// A stretch in which any read failed writes nothing and ends the pass; the
/// backfill counts as done only after a pass without a failed read, so the
/// next pass reads it again.
class WellnessSync {
  WellnessSync({
    required this.store,
    required this.log,
    required this.days,
    required this.clock,
    required this.wellnessOn,
  });

  final HealthStore store;
  final HealthLog log;
  final WellnessRepository days;
  final DateTime Function() clock;

  /// Whether the Wellness switch is on: off, nothing is read for wellness
  /// (§5.3) and what is stored stays.
  final Future<bool> Function() wellnessOn;

  Future<void>? _running;

  /// One pass; a call while one runs waits for it.
  Future<void> refresh() =>
      _running ??= _pass().whenComplete(() => _running = null);

  /// Reads the store into the stored days; nothing when switched off,
  /// without access or without a store.
  Future<void> _pass() async {
    if (!await _on()) return;
    if (await log.since(HealthRecordKind.wellnessAccess) == null) return;
    if (await store.availability() != HealthAvailability.available) return;
    final backfilled =
        await log.since(HealthRecordKind.wellnessBackfilled) != null;
    final now = clock();
    final today = CalendarDay.of(now);
    final start = today.addDays(
      1 - (backfilled ? wellnessRefreshDays : wellnessBackfillDays),
    );
    final reader = WellnessReader(store);
    // Newest first: recent days land even when an older stretch fails.
    for (
      var last = today;
      !last.isBefore(start);
      last = last.addDays(-wellnessChunkDays)
    ) {
      // A switch may go off while a long read runs.
      if (!await _on()) return;
      final first = last.addDays(1 - wellnessChunkDays);
      final read = await reader.read(
        first.isBefore(start) ? start : first,
        last,
        now,
      );
      if (read == null) return;
      for (final day in read) {
        await days.put(day, clock());
      }
    }
    if (!backfilled) {
      await log.mark(HealthRecordKind.wellnessBackfilled, 'on', clock());
    }
  }

  Future<bool> _on() async =>
      await log.enabledSince() != null && await wellnessOn();
}
