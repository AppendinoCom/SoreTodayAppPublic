import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../domain/body/progress_photo.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';

/// The name of [pose] as the lifter reads it.
String poseName(AppLocalizations l10n, PhotoPose? pose) => switch (pose) {
  PhotoPose.front => l10n.photoPoseFront,
  PhotoPose.side => l10n.photoPoseSide,
  PhotoPose.back => l10n.photoPoseBack,
  null => l10n.photoPoseNone,
};

/// A progress photo's image, filling its box.
class PhotoImage extends ConsumerWidget {
  const PhotoImage(this.photo, {this.fit = BoxFit.cover, super.key});

  final ProgressPhoto photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return FutureBuilder<File>(
      future: ref.watch(progressPhotoRepositoryProvider).fileOf(photo),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) return ColoredBox(color: c.bds);
        return Image.file(
          file,
          fit: fit,
          cacheWidth: fit == BoxFit.cover ? 600 : null,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: c.bds,
            child: Icon(Icons.broken_image_outlined, color: c.mu),
          ),
        );
      },
    );
  }
}

/// The note that photos stay on the phone.
class PhotoPrivacyNote extends StatelessWidget {
  const PhotoPrivacyNote({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      key: const Key('photo_privacy'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lock_outline_rounded, size: 16, color: c.mu),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).photoPrivacy,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

/// A segmented picker to choose a pose, or none.
class PoseChoice extends StatelessWidget {
  const PoseChoice({required this.pose, required this.onChanged, super.key});

  final PhotoPose? pose;
  final ValueChanged<PhotoPose?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedPicker<PhotoPose?>(
      values: const [...PhotoPose.values, null],
      selected: pose,
      height: 36,
      keyOf: (option) => Key('photo_pose_${option?.wire ?? 'none'}'),
      labelOf: (option) => poseName(l10n, option),
      onChanged: onChanged,
    );
  }
}
