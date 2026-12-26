import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// [data] as a QR code, dark on white in both themes: what phone cameras
/// read best. Square modules: what every camera reads.
class QrCard extends StatelessWidget {
  const QrCard({required this.data, required this.label, super.key});

  final String data;
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: QrImageView(
        data: data,
        size: 168,
        padding: EdgeInsets.zero,
        semanticsLabel: label,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF111111),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF111111),
        ),
      ),
    ),
  );
}
