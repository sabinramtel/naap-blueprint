import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../data/measure_guides.dart';

/// US-041: where a measurement is taken. A small body figure with the tape
/// drawn in yellow, and one or two sentences on measuring it yourself.
/// It is a normal bottom sheet, so tapping outside closes it.
Future<void> showMeasureInfoSheet(BuildContext context, String key) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.howToMeasure(AppStrings.measureName(key)),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 150,
                height: 220,
                child: CustomPaint(painter: MeasureFigurePainter(key)),
              ),
            ),
            const SizedBox(height: 16),
            Text(MeasureGuides.howTo(key), style: const TextStyle(fontSize: 15, height: 1.4)),
          ],
        ),
      ),
    ),
  );
}

/// Draws a simple front-facing figure in a 150 x 220 box and marks [measureKey].
class MeasureFigurePainter extends CustomPainter {
  final String measureKey;

  MeasureFigurePainter(this.measureKey);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 150;
    final sy = size.height / 220;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    final body = Paint()
      ..color = AppColors.blueSoft
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Head, torso, arms and legs as rounded shapes.
    canvas.drawCircle(p(75, 22), 14 * sx, body);
    canvas.drawCircle(p(75, 22), 14 * sx, outline);
    final torso = Path()
      ..moveTo(p(48, 44).dx, p(48, 44).dy)
      ..lineTo(p(102, 44).dx, p(102, 44).dy)
      ..lineTo(p(96, 110).dx, p(96, 110).dy)
      ..lineTo(p(100, 124).dx, p(100, 124).dy)
      ..lineTo(p(50, 124).dx, p(50, 124).dy)
      ..lineTo(p(54, 110).dx, p(54, 110).dy)
      ..close();
    canvas.drawPath(torso, body);
    canvas.drawPath(torso, outline);
    for (final arm in [
      [p(48, 46), p(34, 88), p(30, 122)],
      [p(102, 46), p(116, 88), p(120, 122)],
    ]) {
      final path = Path()
        ..moveTo(arm[0].dx, arm[0].dy)
        ..lineTo(arm[1].dx, arm[1].dy)
        ..lineTo(arm[2].dx, arm[2].dy);
      canvas.drawPath(path, outline..strokeWidth = 7 * sx);
    }
    outline.strokeWidth = 7 * sx;
    canvas.drawLine(p(64, 124), p(60, 206), outline);
    canvas.drawLine(p(86, 124), p(90, 206), outline);
    outline.strokeWidth = 2;

    final tape = Paint()
      ..color = AppColors.tape
      ..strokeWidth = 4 * sx
      ..strokeCap = StrokeCap.round;
    switch (measureKey) {
      case 'height':
        canvas.drawLine(p(140, 8), p(140, 210), tape);
      case 'chest':
        canvas.drawLine(p(46, 62), p(104, 62), tape);
      case 'waist':
        canvas.drawLine(p(52, 96), p(98, 96), tape);
      case 'hip':
        canvas.drawLine(p(48, 118), p(102, 118), tape);
      case 'shoulder':
        canvas.drawLine(p(48, 44), p(102, 44), tape);
      case 'sleeve':
        canvas.drawLine(p(102, 46), p(116, 88), tape);
        canvas.drawLine(p(116, 88), p(120, 122), tape);
      case 'inseam':
        canvas.drawLine(p(75, 128), p(88, 204), tape);
    }
  }

  @override
  bool shouldRepaint(MeasureFigurePainter oldDelegate) => oldDelegate.measureKey != measureKey;
}
