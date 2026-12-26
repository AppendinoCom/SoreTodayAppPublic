import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/exercise_library_service.dart';
import '../data/media/exercise_media_providers.dart';
import '../domain/model/exercise.dart';
import '../features/common/exercise_media/exercise_motion.dart';
import '../features/common/exercise_placeholder.dart';
import 'dataset_index.dart';
import 'dataset_picture_view.dart';

/// The index of the dataset's pictures; there only where they were turned on.
const datasetIndexAsset = 'assets/library/exercise_media.json';

/// The pictures this build was given. No file is the usual case: the build
/// shows none and asks nobody for any.
final datasetIndexProvider = FutureProvider<DatasetIndex>((ref) async {
  try {
    return DatasetIndex.fromJson(
      jsonDecode(await rootBundle.loadString(datasetIndexAsset)),
    );
  } on Object {
    return DatasetIndex.none;
  }
});

/// The dataset's pictures, loaded from its repository when they are shown.
/// `--dart-define=EXERCISE_MEDIA=off` leaves them out as it does the stills
/// of videos.
class DatasetPictures implements ExerciseMotions {
  const DatasetPictures();

  @override
  ExerciseMotion? watch(WidgetRef ref, Exercise exercise) {
    if (!ref.watch(videoStillsBuiltInProvider)) return null;
    final index = ref.watch(datasetIndexProvider).value ?? DatasetIndex.none;
    if (index.stems.isEmpty) return null;
    final byName = exercise.libraryId == null
        ? ref.watch(exerciseNameMatcherProvider).value
        : null;
    final picture = index.pictureOf(exercise, matchName: byName?.match);
    return picture == null
        ? null
        : DatasetMotion(
            picture,
            placeholder: ExercisePlaceholder(
              muscle: exercise.primaryMuscles.firstOrNull,
              equipment: exercise.equipment.firstOrNull,
            ),
          );
  }
}

class DatasetMotion implements ExerciseMotion {
  const DatasetMotion(this.picture, {required this.placeholder});

  final DatasetPicture picture;

  /// Stands there until a picture is loaded and where none can be.
  final Widget placeholder;

  @override
  Widget still() => DatasetStill(picture: picture, placeholder: placeholder);

  @override
  Widget moving({Key? key}) =>
      DatasetPictureView(key: key, picture: picture, placeholder: placeholder);
}
