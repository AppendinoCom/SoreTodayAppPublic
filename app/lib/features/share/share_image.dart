import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/share/share_card.dart';
import '../common/file_transfer.dart';
import 'workout_share_card.dart';

/// Draws what [boundary] holds (a [WorkoutShareCard] of [format]) as a PNG
/// of exactly the format's pixel size.
Future<Uint8List> renderSharePng(
  RenderRepaintBoundary boundary,
  ShareFormat format,
) async {
  final image = await boundary.toImage(pixelRatio: shareCardPixelRatio(format));
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw StateError('The card could not be encoded.');
    return bytes.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// The file name of a workout image: `sore-today-2026-12-08-square.png`.
String shareImageFileName(DateTime startedAt, ShareFormat format) {
  final day = startedAt.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return 'sore-today-${day.year}-${two(day.month)}-${two(day.day)}'
      '-${format.name}.png';
}

/// Writes [png] into the share directory and hands it to the system's
/// share sheet. Nothing leaves the phone unless the lifter sends it on.
/// [origin] is where the sheet points on a tablet.
typedef ShareImage = Future<void> Function(
  List<int> png,
  String fileName, {
  ui.Rect? origin,
});

final shareImageProvider = Provider<ShareImage>((ref) {
  final directory = ref.watch(shareDirectoryProvider);
  return (png, fileName, {origin}) async {
    final file = File('${(await directory()).path}/$fileName');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: origin,
      ),
    );
  };
});
