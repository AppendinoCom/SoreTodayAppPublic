import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body/progress_photo.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

ProgressPhoto _p(String id, int day, PhotoPose? pose, int minute) =>
    ProgressPhoto(
      id: id,
      day: CalendarDay(2026, 12, day),
      fileName: '$id.jpg',
      pose: pose,
      addedAt: DateTime.utc(2026, 12, day, 8, minute),
    );

void main() {
  final photos = [
    _p('a', 1, PhotoPose.back, 0),
    _p('b', 1, null, 1),
    _p('c', 1, PhotoPose.front, 2),
    _p('d', 8, PhotoPose.side, 0),
    _p('e', 4, PhotoPose.front, 0),
  ];

  test('photos by day, latest day first, front side back then none', () {
    final days = photosByDay(photos);
    expect(days.map((d) => d.day.day), [8, 4, 1]);
    expect(days.last.photos.map((p) => p.id), ['c', 'a', 'b']);
  });

  test('a comparison starts with the oldest and the latest day', () {
    final days = photosByDay(photos);
    final (before, after) = defaultComparison(days)!;
    expect(before.day.day, 1);
    expect(after.day.day, 8);
    expect(defaultComparison(days.take(1).toList()), isNull);
  });

  test('each side shows the pose asked for, else the first of the day', () {
    final days = photosByDay(photos);
    expect(photoToCompare(days.last, PhotoPose.back)!.id, 'a');
    expect(photoToCompare(days.first, PhotoPose.front)!.id, 'd');
    expect(photoToCompare(days.last, null)!.id, 'b');
  });

  test('poses read from their wire names', () {
    expect(PhotoPose.ofWire('side'), PhotoPose.side);
    expect(PhotoPose.ofWire(null), isNull);
    expect(PhotoPose.ofWire('top'), isNull);
  });
}
