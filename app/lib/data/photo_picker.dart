import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Where a new photo comes from.
enum PhotoSource { camera, library }

/// Takes or picks a photo; `null` when the lifter backs out. Throws when the
/// camera or the library cannot be used (permission refused). A test puts
/// its own here.
typedef PickPhoto = Future<File?> Function(PhotoSource source);

/// Picks a progress photo, large enough to compare in detail.
final pickPhotoProvider = Provider<PickPhoto>((ref) => _picker(maxSide: 2400));

/// Picks the photo of an exercise, no larger than a phone's screen shows.
final pickExercisePhotoProvider = Provider<PickPhoto>(
  (ref) => _picker(maxSide: 1280),
);

/// Asks the phone's camera or library; the photo's longer side is scaled
/// down to [maxSide] pixels.
PickPhoto _picker({required double maxSide}) => (source) async {
  final picked = await ImagePicker().pickImage(
    source: source == PhotoSource.camera
        ? ImageSource.camera
        : ImageSource.gallery,
    maxWidth: maxSide,
    maxHeight: maxSide,
    imageQuality: 88,
    requestFullMetadata: false,
  );
  return picked == null ? null : File(picked.path);
};
