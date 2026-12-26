import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/watch/watch_revision.dart';
import 'package:soretoday/domain/watch/watch_view.dart';

void main() {
  test('revisions start from the clock and always grow', () {
    final revisions = WatchRevisions();
    final at = DateTime.utc(2026, 12, 9, 18);
    final first = revisions.next(at);
    expect(first, at.millisecondsSinceEpoch);
    expect(revisions.next(at), first + 1);
    // A clock set back does not take the numbers back.
    expect(revisions.next(at.subtract(const Duration(hours: 1))), first + 2);
    expect(revisions.next(at.add(const Duration(seconds: 1))), first + 1000);
  });

  test('an idle state says so outright and names the finished workout', () {
    final state = WatchState(
      sentAt: DateTime.utc(2026, 12, 9),
      finishedId: 'w1',
    ).withRevision(7);
    final json = state.toJson();
    expect(json.containsKey('workout'), isTrue);
    expect(json['workout'], isNull);
    expect(json['finishedId'], 'w1');
    expect(json['rev'], 7);
  });

  test('the revision is not part of what the state says', () {
    final state = WatchState(sentAt: DateTime.utc(2026, 12, 9));
    expect(state.withRevision(1).contentKey, state.withRevision(2).contentKey);
  });
}
