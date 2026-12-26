import '../week_plan/calendar_day.dart';

/// Which way the lifter faces in a progress photo.
enum PhotoPose {
  front('front'),
  side('side'),
  back('back');

  const PhotoPose(this.wire);

  final String wire;

  static PhotoPose? ofWire(String? wire) =>
      values.where((pose) => pose.wire == wire).firstOrNull;
}

/// A progress photo. It lives on this device only: the file is in the
/// app's documents folder and neither the file nor this record is synced,
/// backed up or sent anywhere.
class ProgressPhoto {
  const ProgressPhoto({
    required this.id,
    required this.day,
    required this.fileName,
    required this.addedAt,
    this.pose,
  });

  final String id;
  final CalendarDay day;

  /// The file's name inside the app's photo folder.
  final String fileName;
  final PhotoPose? pose;

  /// When it was added; orders the photos of one day.
  final DateTime addedAt;
}

/// The photos of one day.
class PhotoDay {
  const PhotoDay(this.day, this.photos);

  final CalendarDay day;

  /// Front, side, back, then those without a pose; the same pose in the
  /// order added.
  final List<ProgressPhoto> photos;
}

/// [photos] by day, latest day first.
List<PhotoDay> photosByDay(Iterable<ProgressPhoto> photos) {
  final byDay = <CalendarDay, List<ProgressPhoto>>{};
  for (final photo in photos) {
    (byDay[photo.day] ??= []).add(photo);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final day in days) PhotoDay(day, byDay[day]!..sort(_byPoseThenAdded)),
  ];
}

int _byPoseThenAdded(ProgressPhoto a, ProgressPhoto b) {
  final pose = _poseRank(a.pose).compareTo(_poseRank(b.pose));
  return pose != 0 ? pose : a.addedAt.compareTo(b.addedAt);
}

int _poseRank(PhotoPose? pose) => pose?.index ?? PhotoPose.values.length;

/// The photo of [day] to compare in [pose]: the first one in that pose,
/// else the first of the day.
ProgressPhoto? photoToCompare(PhotoDay day, PhotoPose? pose) =>
    day.photos.where((photo) => photo.pose == pose).firstOrNull ??
    day.photos.firstOrNull;

/// The two days a comparison starts with: the oldest and the latest;
/// `null` with fewer than two days.
(PhotoDay, PhotoDay)? defaultComparison(List<PhotoDay> days) =>
    days.length < 2 ? null : (days.last, days.first);
