import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../data/photo_picker.dart';
import '../../data/providers.dart';
import '../../domain/body/progress_photo.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import 'body_weight_text.dart';
import 'photo_widgets.dart';
import '../common/notice/notice.dart';
import '../common/photo_source_sheet.dart';

/// Asks camera or library, takes or picks the photo, then lets the lifter
/// set its day and pose before it is kept.
Future<void> addProgressPhoto(BuildContext context, WidgetRef ref) async {
  final picked = await choosePhoto(context, ref.read(pickPhotoProvider));
  if (picked == null || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => _NewPhotoSheet(picked),
  );
}

class _NewPhotoSheet extends ConsumerStatefulWidget {
  const _NewPhotoSheet(this.file);

  final File file;

  @override
  ConsumerState<_NewPhotoSheet> createState() => _NewPhotoSheetState();
}

class _NewPhotoSheetState extends ConsumerState<_NewPhotoSheet> {
  late final CalendarDay _today = CalendarDay.of(ref.read(clockProvider)());
  late CalendarDay _day = _today;
  PhotoPose? _pose = PhotoPose.front;
  var _saving = false;

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.at(12, 0),
      firstDate: DateTime(1990),
      lastDate: _today.at(12, 0),
    );
    if (picked != null) setState(() => _day = CalendarDay.of(picked));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final notices = Notices.of(context);
    final failed = AppLocalizations.of(context).photoFailed;
    try {
      await ref
          .read(progressPhotoRepositoryProvider)
          .add(
            id: ref.read(bodyIdProvider)('pp'),
            source: widget.file,
            day: _day,
            pose: _pose,
            addedAt: ref.read(clockProvider)(),
          );
    } on Object {
      notices.error(failed);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.photoNewTitle,
              style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.field),
              child: SizedBox(
                height: 260,
                child: Image.file(widget.file, fit: BoxFit.contain),
              ),
            ),
            ListTile(
              key: const Key('photo_day'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event_rounded, color: c.mu),
              title: Text(
                l10n.bodyDate,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
              subtitle: Text(
                weighInDay(l10n, _day, _today),
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: c.li),
              onTap: _pickDay,
            ),
            Text(
              l10n.photoPose,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 6),
            PoseChoice(
              pose: _pose,
              onChanged: (pose) => setState(() => _pose = pose),
            ),
            const SizedBox(height: 12),
            const PhotoPrivacyNote(),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('photo_save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.bodySave),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks before a photo is deleted for good; `true` to delete.
Future<bool> confirmPhotoDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(l10n.photoDeleteConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.photoCancel),
        ),
        TextButton(
          key: const Key('photo_delete_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.photoDelete),
        ),
      ],
    ),
  );
  return yes ?? false;
}
