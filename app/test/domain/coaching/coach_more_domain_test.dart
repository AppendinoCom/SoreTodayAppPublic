import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/coaching/client_calendar.dart';
import 'package:soretoday/domain/coaching/client_workout_detail.dart';
import 'package:soretoday/domain/coaching/coach_overview.dart';
import 'package:soretoday/domain/coaching/coach_people.dart';
import 'package:soretoday/domain/coaching/planned_draft.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../../support/coach_fixtures.dart';
import '../../support/coach_more_fixtures.dart';

void main() {
  group('notifications', () {
    test('name the other person and the day a session was missed for', () {
      final list = CoachNotifications.fromWire(notificationsJson());
      final [finished, missed, joined] = list.items;
      expect(finished.who, 'Sam Client');
      expect(finished.records, 2);
      expect(finished.workoutId, 'w-1');
      expect(missed.kind, CoachNotificationKind.plannedMissed);
      expect(missed.day, CalendarDay(2026, 12, 2));
      expect(joined.who, 'RILE-Y234');
      expect(joined.unread, isFalse);
    });

    test('a request from a coach names the coach', () {
      final request = CoachNotification.fromWire({
        'id': 'n',
        'kind': 'coach_request',
        'payload': {'coach_display_name': 'Head Coach'},
        'created_at': '2026-12-04T10:00:00.000Z',
        'read_at': null,
      });
      expect(request.who, 'Head Coach');
    });
  });

  test('pending requests split into received and sent', () {
    final links = [
      for (final json in relationshipsJson()) CoachRelationship.fromWire(json),
    ];
    final pending = pendingRequests(links, coachUserId);
    expect(pending.incoming.map((l) => l.id), ['rel-in']);
    expect(pending.sent.map((l) => l.id), ['rel-out']);
  });

  test('an invite is open until used, revoked or past its end', () {
    final invite = CoachInvite(
      id: 'i',
      status: InviteStatus.pending,
      createdAt: DateTime.utc(2026, 12, 1),
      expiresAt: DateTime.utc(2026, 12, 15),
    );
    expect(invite.openAt(DateTime.utc(2026, 12, 5)), isTrue);
    expect(invite.openAt(DateTime.utc(2026, 12, 16)), isFalse);
  });

  test('a month shows from its first Monday to its last Sunday', () {
    final weeks = monthWeeks(CalendarDay(2026, 12, 17));
    expect(weeks, hasLength(5));
    expect(weeks.first.first, CalendarDay(2026, 11, 30));
    expect(weeks.last.last, CalendarDay(2027, 1, 3));
  });

  group('a planned session', () {
    final existing = PlannedItem.fromWire({
      'id': 'p',
      'day': '2026-12-08',
      'kind': 'strength',
      'sort_order': 2,
      'document': {
        'title': 'Hinge & Pull',
        'minutes': 60,
        'strength': {
          'source': 'program',
          'programId': 'coach.strength-block',
          'weekNumber': 1,
          'dayId': 'b',
        },
        'fixed': true,
      },
    });

    test('new from a routine takes the routine\'s name', () {
      final draft = PlannedDraft(
        day: CalendarDay(2026, 12, 8),
        routineId: 'r-a',
        minutes: 45,
      );
      expect(plannedDocument(draft, routineName: 'Full Body A'), {
        'title': 'Full Body A',
        'minutes': 45,
        'strength': {'source': 'routine', 'routineId': 'r-a'},
      });
    });

    test('a change keeps what the form does not edit', () {
      final draft = PlannedDraft.of(existing).copyWith(title: 'Pull day');
      expect(plannedDocument(draft, existing: existing), {
        'title': 'Pull day',
        'minutes': 60,
        'strength': {
          'source': 'program',
          'programId': 'coach.strength-block',
          'weekNumber': 1,
          'dayId': 'b',
        },
        'fixed': true,
      });
    });

    test('another kind starts the document over', () {
      final draft = PlannedDraft.of(
        existing,
      ).copyWith(kind: PlannedKind.cardio, title: '', cardioType: () => 'easy');
      expect(plannedDocument(draft, existing: existing), {
        'minutes': 60,
        'cardio': {'type': 'easy'},
      });
      expect(draft.complete, isTrue);
    });

    test('blocks stay until the kind or the length changes', () {
      final built = PlannedItem.fromWire({
        'id': 'c',
        'day': '2026-12-08',
        'kind': 'cardio',
        'document': {
          'title': 'Ride',
          'minutes': 15,
          'cardio': {
            'type': 'intervals',
            'segments': [
              {'seconds': 900},
            ],
          },
        },
      });
      Object? partsOf(PlannedDraft draft) =>
          (plannedDocument(draft, existing: built)['cardio']!
              as Map)['segments'];
      final draft = PlannedDraft.of(built);
      expect(partsOf(draft.copyWith(title: 'Hard ride')), hasLength(1));
      expect(partsOf(draft.copyWith(minutes: () => 30)), isNull);
      expect(partsOf(draft.copyWith(cardioType: () => 'easy')), isNull);
    });

    test('a rest day needs nothing more', () {
      final draft = PlannedDraft(
        day: CalendarDay(2026, 12, 8),
        kind: PlannedKind.rest,
      );
      expect(draft.complete, isTrue);
      expect(plannedDocument(draft), isEmpty);
    });
  });

  test('a workout holds only the records set in it', () {
    final workout = ClientWorkoutDetail.fromWire(
      workoutJson(),
      records: recordsJson(),
    );
    expect(workout.recordsOf('lib.0025').map((r) => r.kind), [
      RecordKind.heaviestWeight,
    ]);
    expect(workout.note, 'Felt strong, knee fine.');
    expect(workout.exercises.single.sets.first.warmup, isTrue);
    expect(workout.durationSeconds, 3000);
  });

  test('a client of the overview carries the link to end', () {
    final overview = CoachOverview.fromWire(overviewJson());
    expect(overview.client(samId)?.client.relationshipId, 'rel-$samId');
  });
}
