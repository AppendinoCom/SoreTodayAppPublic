import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// The lifter's own photo of an exercise, filling the box it is in;
/// [fallback] where its file cannot be read.
class ExercisePhotoImage extends StatelessWidget {
  const ExercisePhotoImage({
    required this.photo,
    required this.side,
    required this.fallback,
    this.fit = BoxFit.cover,
    super.key,
  });

  final File photo;

  /// The longer side of the box: the photo is read no larger than it needs.
  final double side;
  final Widget fallback;
  final BoxFit fit;

  /// How much longer than the box the photo is read, as covering the box
  /// cuts off what a photo of another shape has more.
  static const _slack = 1.5;

  @override
  Widget build(BuildContext context) {
    final pixels = (side * _slack * MediaQuery.devicePixelRatioOf(context))
        .round();
    return Image(
      image: ResizeImage(
        FileImage(photo),
        width: pixels,
        height: pixels,
        policy: ResizeImagePolicy.fit,
      ),
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
