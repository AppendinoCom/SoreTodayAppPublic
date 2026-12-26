import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../data/photo_picker.dart';
import '../../l10n/generated/app_localizations.dart';
import 'notice/notice.dart';

/// Asks camera or library, then takes or picks the photo with [pick].
/// `null` when the lifter backs out or, with a notice, when the phone does
/// not let the app at either.
Future<File?> choosePhoto(BuildContext context, PickPhoto pick) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final source = await showModalBottomSheet<PhotoSource>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => const _SourceSheet(),
  );
  if (source == null) return null;
  try {
    return await pick(source);
  } on Object {
    notices.error(l10n.photoFailed);
    return null;
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('photo_take'),
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoTake),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            key: const Key('photo_pick'),
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoPick),
            onTap: () => Navigator.of(context).pop(PhotoSource.library),
          ),
        ],
      ),
    );
  }
}
