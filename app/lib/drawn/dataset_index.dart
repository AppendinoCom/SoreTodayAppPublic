import '../domain/library/exercise_library.dart';
import '../domain/library/library_link.dart';
import '../domain/media/youtube.dart';
import '../domain/model/exercise.dart';

/// Who the dataset's pictures belong to; stands by every one of them.
const datasetCredit = '© Gym visual';

/// Which picture of the exercise dataset belongs to a library exercise.
/// Written by `scripts/exercise-pictures.mjs`; a build without that file has
/// none (docs/EXERCISE_PICTURES.md).
class DatasetIndex {
  const DatasetIndex({required this.revision, required this.stems});

  /// Reads the bundled index; anything malformed yields no pictures at all.
  factory DatasetIndex.fromJson(Object? json) {
    if (json is! Map<String, Object?>) return none;
    final revision = json['revision'];
    final files = json['files'];
    if (revision is! String || !_revision.hasMatch(revision)) return none;
    if (files is! Map<String, Object?>) return none;
    return DatasetIndex(
      revision: revision,
      stems: {
        for (final MapEntry(:key, :value) in files.entries)
          if (value is String && _stem.hasMatch(value)) key: value,
      },
    );
  }

  static const none = DatasetIndex(revision: '', stems: {});

  /// The dataset's commit the pictures are taken from.
  final String revision;

  /// File name without extension by library id.
  final Map<String, String> stems;

  /// The picture of [exercise]: of its library exercise, or of the one
  /// [matchName] finds by its name. `null` for an exercise with a video,
  /// whose still shows the exercise itself, for one the lifter said is not
  /// the library's, and where the dataset has none.
  DatasetPicture? pictureOf(
    Exercise exercise, {
    LibraryEntry? Function(String name)? matchName,
  }) {
    if (youtubeVideoId(exercise.videoUrl) != null) return null;
    final linked = exercise.libraryId;
    if (linked == unlinkedLibraryId) return null;
    final stem = stems[linked ?? matchName?.call(exercise.name)?.id];
    return stem == null ? null : DatasetPicture(_folder(revision), stem);
  }

  static String _folder(String revision) =>
      'https://cdn.jsdelivr.net/gh/hasaneyldrm/exercises-dataset@$revision';

  static final _revision = RegExp(r'^[0-9a-f]{40}$');
  static final _stem = RegExp(r'^[0-9A-Za-z_-]{1,64}$');
}

/// The still and the animation of one exercise, by their addresses.
class DatasetPicture {
  const DatasetPicture(this._folder, this._stem);

  final String _folder;
  final String _stem;

  String get still => '$_folder/images/$_stem.jpg';
  String get animation => '$_folder/videos/$_stem.gif';

  @override
  bool operator ==(Object other) =>
      other is DatasetPicture &&
      other._folder == _folder &&
      other._stem == _stem;

  @override
  int get hashCode => Object.hash(_folder, _stem);
}
