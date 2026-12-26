import '../library/muscles.dart';
import '../week_plan/calendar_day.dart';
import 'activity_demand.dart';
import 'planned_session.dart';
import 'strength_load.dart';

/// How many hours before a key activity stay free of heavy work for the
/// part it loads: counted in days, the day of it and the two before.
const protectedHours = 48;

/// From this many days before a race the lifting gets lighter.
const taperDays = 14;

/// The share of the sets a lifting day keeps before a race: 60 % (40 %
/// fewer) from two weeks out, 40 % (60 % fewer) in the last week. The
/// weights and reps stay: volume goes down, intensity is kept.
double taperShare(int daysBeforeRace) => daysBeforeRace < 1
    ? 1
    : daysBeforeRace <= 7
    ? 0.4
    : daysBeforeRace <= taperDays
    ? 0.6
    : 1;

/// The part of the body an activity loads most: the legs (a run, a ride,
/// a hike, a match) or the upper body (a swim). `null` when it loads
/// neither much (a rest day).
ProtectedPart? partOf(PlannedSession activity) {
  final demand = demandOf(activity);
  if (demand.legs <= 0 && demand.upper <= 0) return null;
  return demand.upper > demand.legs ? ProtectedPart.upper : ProtectedPart.legs;
}

/// What a key activity keeps free of heavy work before it.
enum ProtectedPart { legs, upper }

/// Whether lifting [load] is heavy work for [part]: heavy legs for the
/// legs; the back or the shoulders for the upper body.
bool isHeavyFor(StrengthLoad load, ProtectedPart part) => switch (part) {
  ProtectedPart.legs => load.legHeavy,
  ProtectedPart.upper =>
    load.regions.contains(MuscleRegion.back) ||
        load.regions.contains(MuscleRegion.shoulders),
};

/// Whether [day] is within the protected hours of [activity]: its day or
/// one of the two before.
bool isProtecting(PlannedSession activity, CalendarDay day) {
  final before = day.daysUntil(activity.day);
  return before >= 0 && before * 24 <= protectedHours;
}

/// One day of the program in the week, as it stands after this week's
/// moves.
class ProgramSlot {
  const ProgramSlot({
    required this.day,
    required this.dayId,
    required this.title,
    required this.load,
    this.trained = false,
  });

  final CalendarDay day;
  final String dayId;

  /// The program day's name, e.g. `Lower`.
  final String title;
  final StrengthLoad load;

  /// A workout of it was started already: it stays where it is.
  final bool trained;
}

/// What a proposal offers.
enum ProposalKind {
  /// Trade the day with another day of the week (or move it to a free
  /// one): the program's own schedule stays as it is.
  swap,

  /// Keep the day, lighter on the part: one fewer working set on each of
  /// its lifts, stopped further from failure.
  milder,

  /// Keep the day, fewer sets before a race ([taperShare]).
  taper,
}

/// One proposal about a program day because of an activity that matters:
/// [activity] is the reason, [slot] the day it is about.
class ProgramProposal {
  const ProgramProposal({
    required this.kind,
    required this.activity,
    required this.slot,
    required this.part,
    this.swapWith,
    this.other,
    this.share = 1,
  });

  final ProposalKind kind;
  final PlannedSession activity;
  final ProgramSlot slot;

  /// The part the activity loads; for a taper the whole body counts.
  final ProtectedPart part;

  /// For a swap: the day [slot] goes to, and the program day that comes
  /// from there (`null` when it is free).
  final CalendarDay? swapWith;
  final ProgramSlot? other;

  /// For a taper: the share of the sets kept.
  final double share;

  /// How the answer to it is kept on the activity: one answer per
  /// program day.
  String get key => keyOf(slot.day);

  static String keyOf(CalendarDay day) => 'day:${day.toIso()}';
}

/// The one proposal to offer now, the earliest day first; `null` when
/// nothing conflicts or every conflict was answered.
///
/// A key or race [activities] item that is not skipped conflicts with a
/// program day of [slots] heavy for the part it loads ([isHeavyFor]) on
/// its day or the two before ([isProtecting]). For it a swap with
/// another day of the week from [today] on is proposed when one keeps
/// every protected day free and puts no heavy legs next to heavy legs
/// ([swapFor]); else a milder version of the day. A race also asks for
/// lighter lifting in the two weeks before it ([taperShare]): a taper
/// for each program day then that is not in conflict.
ProgramProposal? proposalFor({
  required CalendarDay today,
  required List<ProgramSlot> slots,
  required List<PlannedSession> activities,
}) {
  final all = proposalsFor(today: today, slots: slots, activities: activities);
  return all.isEmpty ? null : all.first;
}

/// Every proposal not answered yet, the earliest day first ([proposalFor]).
List<ProgramProposal> proposalsFor({
  required CalendarDay today,
  required List<ProgramSlot> slots,
  required List<PlannedSession> activities,
}) {
  final open = [
    for (final s in slots)
      if (!s.trained && !s.day.isBefore(today)) s,
  ];
  final protecting = [
    for (final a in activities)
      if (a.importance.protects &&
          !a.isSkipped &&
          !(a.activity?.done ?? false) &&
          !a.day.isBefore(today))
        a,
  ];
  final out = <ProgramProposal>[];
  final seen = <CalendarDay>{};
  for (final slot in open) {
    for (final activity in protecting) {
      if (activity.activity!.answers.containsKey(
        ProgramProposal.keyOf(slot.day),
      )) {
        seen.add(slot.day);
        continue;
      }
      final part = partOf(activity);
      if (part == null || seen.contains(slot.day)) continue;
      if (isProtecting(activity, slot.day) && isHeavyFor(slot.load, part)) {
        out.add(
          swapFor(slot, activity, part, today, slots, protecting) ??
              ProgramProposal(
                kind: ProposalKind.milder,
                activity: activity,
                slot: slot,
                part: part,
              ),
        );
        seen.add(slot.day);
      }
    }
  }
  for (final slot in open) {
    if (seen.contains(slot.day)) continue;
    for (final race in protecting) {
      if (race.importance != ActivityImportance.race) continue;
      if (race.activity!.answers.containsKey(ProgramProposal.keyOf(slot.day))) {
        break;
      }
      final share = taperShare(slot.day.daysUntil(race.day));
      if (share >= 1) continue;
      out.add(
        ProgramProposal(
          kind: ProposalKind.taper,
          activity: race,
          slot: slot,
          part: partOf(race) ?? ProtectedPart.legs,
          share: share,
        ),
      );
      break;
    }
  }
  return out..sort((a, b) => a.slot.day.compareTo(b.slot.day));
}

/// The swap that frees [slot]'s day for [activity]: another day of its
/// week, from [today] on and not trained, where [slot] can go without a
/// conflict, and whose own program day (if any) fits on [slot]'s day.
/// The nearest such day wins, a later one on a tie. `null` when there is
/// none.
ProgramProposal? swapFor(
  ProgramSlot slot,
  PlannedSession activity,
  ProtectedPart part,
  CalendarDay today,
  List<ProgramSlot> slots,
  List<PlannedSession> protecting,
) {
  final byDay = {for (final s in slots) s.day: s};
  final candidates =
      [
        for (final day in slot.day.week)
          if (day != slot.day &&
              !day.isBefore(today) &&
              !(byDay[day]?.trained ?? false))
            day,
      ]..sort((a, b) {
        final near = slot.day
            .daysUntil(a)
            .abs()
            .compareTo(slot.day.daysUntil(b).abs());
        return near != 0 ? near : b.compareTo(a);
      });
  for (final day in candidates) {
    final other = byDay[day];
    final moved = {
      for (final s in slots)
        if (s.day != slot.day && s.day != day) s.day: s.load,
      day: slot.load,
      if (other != null) slot.day: other.load,
    };
    if (_fits(moved, protecting)) {
      return ProgramProposal(
        kind: ProposalKind.swap,
        activity: activity,
        slot: slot,
        part: part,
        swapWith: day,
        other: other,
      );
    }
  }
  return null;
}

/// Whether the lifting of [week] (by day) leaves every protected day of
/// [protecting] free and puts no heavy legs on two days in a row.
bool _fits(
  Map<CalendarDay, StrengthLoad> week,
  List<PlannedSession> protecting,
) {
  for (final MapEntry(key: day, value: load) in week.entries) {
    for (final activity in protecting) {
      final part = partOf(activity);
      if (part != null &&
          isProtecting(activity, day) &&
          isHeavyFor(load, part)) {
        return false;
      }
    }
    final next = week[day.addDays(1)];
    if (load.legHeavy && (next?.legHeavy ?? false)) return false;
  }
  return true;
}
