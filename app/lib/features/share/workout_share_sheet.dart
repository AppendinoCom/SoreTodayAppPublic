import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/share/share_card.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'share_data.dart';
import 'share_image.dart';
import 'share_text.dart';
import 'workout_share_card.dart';
import '../common/notice/notice.dart';

/// Opens the preview of the image of the workout [workoutId]: the card,
/// its shape, light or dark, what to hide, and a button that hands the
/// image to the system's share sheet.
Future<void> showWorkoutShareSheet(
  BuildContext context, {
  required String workoutId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => WorkoutShareSheet(workoutId: workoutId),
);

/// The share preview of one workout.
class WorkoutShareSheet extends ConsumerStatefulWidget {
  const WorkoutShareSheet({required this.workoutId, super.key});

  final String workoutId;

  @override
  ConsumerState<WorkoutShareSheet> createState() => _WorkoutShareSheetState();
}

class _WorkoutShareSheetState extends ConsumerState<WorkoutShareSheet> {
  final _boundary = GlobalKey();
  ShareOptions? _options;
  bool _isSharing = false;

  Future<void> _share(ShareCard card) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final boundary =
        _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _isSharing = true);
    try {
      final png = await renderSharePng(boundary, card.format);
      await ref.read(shareImageProvider)(
        png,
        shareImageFileName(card.startedAt, card.format),
        origin: origin,
      );
    } on Object {
      notices.error(l10n.shareCardFailed);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final data = ref.watch(workoutShareDataProvider(widget.workoutId)).value;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final weighIn = ref.watch(latestBodyWeightProvider);
    final options =
        _options ??
        ShareOptions(isDark: Theme.of(context).brightness == Brightness.dark);
    void change(ShareOptions next) => setState(() => _options = next);
    final card = data == null
        ? null
        : buildShareCard(
            data.workout,
            options: options,
            title: data.title,
            records: data.records,
            distanceIds: data.distanceIds,
            bodyWeightKg: weighIn?.kilograms,
          );
    final units = ShareUnits(
      weight: prefs.weightUnit,
      distance: prefs.distanceUnit,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.shareCardTitle,
            style: AppText.section.copyWith(color: c.tx),
          ),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (card == null)
                    const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    _Preview(
                      boundary: _boundary,
                      child: WorkoutShareCard(
                        card: card,
                        names: data!.names,
                        isDark: options.isDark,
                        units: units,
                      ),
                    ),
                  const SizedBox(height: 14),
                  _Controls(
                    options: options,
                    hasBodyWeight: weighIn != null,
                    onChanged: change,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: card == null || _isSharing ? null : () => _share(card),
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(l10n.shareAction),
          ),
        ],
      ),
    );
  }
}

/// The card scaled down to fit the sheet; drawn at full size on share.
class _Preview extends StatelessWidget {
  const _Preview({required this.boundary, required this.child});

  final GlobalKey boundary;
  final WorkoutShareCard child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final size = shareCardLogicalSize(child.card.format);
    final height = MediaQuery.sizeOf(context).height * 0.42;
    return Semantics(
      image: true,
      label: l10n.shareCardImageLabel,
      child: SizedBox(
        height: height,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: c.bds),
              boxShadow: context.shadows.card,
            ),
            child: FittedBox(
              child: SizedBox.fromSize(
                size: size,
                child: RepaintBoundary(key: boundary, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.options,
    required this.hasBodyWeight,
    required this.onChanged,
  });

  final ShareOptions options;
  final bool hasBodyWeight;
  final ValueChanged<ShareOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    Widget toggle(String label, bool value, ValueChanged<bool>? onToggle) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
          value: value,
          onChanged: onToggle,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedPicker<ShareFormat>(
          values: ShareFormat.values,
          selected: options.format,
          labelOf: (format) => switch (format) {
            ShareFormat.square => l10n.shareCardSquare,
            ShareFormat.story => l10n.shareCardStory,
          },
          onChanged: (format) => onChanged(options.copyWith(format: format)),
        ),
        const SizedBox(height: 8),
        SegmentedPicker<bool>(
          values: const [false, true],
          selected: options.isDark,
          labelOf: (isDark) =>
              isDark ? l10n.shareCardDark : l10n.shareCardLight,
          onChanged: (isDark) => onChanged(options.copyWith(isDark: isDark)),
        ),
        const SizedBox(height: 4),
        toggle(
          l10n.shareCardHideWeights,
          options.hideWeights,
          (on) => onChanged(options.copyWith(hideWeights: on)),
        ),
        if (hasBodyWeight)
          toggle(
            l10n.shareCardHideBodyWeight,
            options.hideWeights || options.hideBodyWeight,
            options.hideWeights
                ? null
                : (on) => onChanged(options.copyWith(hideBodyWeight: on)),
          ),
      ],
    );
  }
}
