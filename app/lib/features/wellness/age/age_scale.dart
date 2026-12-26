import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/biological_age_rules.dart';
import '../../../l10n/generated/app_localizations.dart';

/// A track from age − 12 to age + 12 with the calendar age marked and the
/// estimate as a ring on it (board A1–A3): teal when younger, amber when
/// older, the stretch between them filled.
class AgeScale extends StatelessWidget {
  const AgeScale({required this.age, required this.estimate, super.key});

  final int age;
  final double estimate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    const most = AgeRules.mostYears;
    final caption = AppText.caption.copyWith(color: c.mu);
    return Column(
      key: const Key('age_scale'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 26,
          width: double.infinity,
          child: CustomPaint(
            painter: _ScalePainter(
              share: ((estimate - age) / (2 * most) + 0.5).clamp(0, 1),
              track: c.seg,
              fill: estimate <= age ? c.ac : c.am,
              tick: c.tx,
              rim: c.card,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('${age - most.round()}', style: caption),
            Expanded(
              child: Text(
                l10n.baYourAge(age),
                textAlign: TextAlign.center,
                style: caption,
              ),
            ),
            Text('${age + most.round()}', style: caption),
          ],
        ),
      ],
    );
  }
}

class _ScalePainter extends CustomPainter {
  const _ScalePainter({
    required this.share,
    required this.track,
    required this.fill,
    required this.tick,
    required this.rim,
  });

  /// Where the estimate sits, 0 at age − 12 and 1 at age + 12.
  final double share;
  final Color track, fill, tick, rim;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final w = size.width;
    final at = share * w;
    canvas
      ..drawRRect(
        RRect.fromLTRBR(0, mid - 4, w, mid + 4, const Radius.circular(4)),
        Paint()..color = track,
      )
      ..drawRRect(
        RRect.fromLTRBR(
          at < w / 2 ? at : w / 2,
          mid - 4,
          at < w / 2 ? w / 2 : at,
          mid + 4,
          const Radius.circular(4),
        ),
        Paint()..color = fill,
      )
      ..drawRRect(
        RRect.fromLTRBR(
          w / 2 - 1.25,
          0,
          w / 2 + 1.25,
          size.height,
          const Radius.circular(2),
        ),
        Paint()..color = tick,
      )
      ..drawCircle(Offset(at, mid), 9, Paint()..color = fill)
      ..drawCircle(Offset(at, mid), 6, Paint()..color = rim);
  }

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.share != share || old.fill != fill || old.track != track;
}
