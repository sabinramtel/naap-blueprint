import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../utils/framing_check.dart';

/// The body shape drawn over the camera picture (US-030).
///
/// It shows where to stand: a front-facing shape for the front photo and a
/// side-on shape for the side photo. It turns green when the whole body is
/// inside it, and the hint above it says what to do when not.
class BodyOutlineOverlay extends StatelessWidget {
  final ScanView view;
  final FramingResult framing;

  const BodyOutlineOverlay({super.key, required this.view, required this.framing});

  static String? hintText(FramingHint hint) {
    switch (hint) {
      case FramingHint.none:
        return null;
      case FramingHint.noBody:
        return AppStrings.standInView;
      case FramingHint.stepBack:
        return AppStrings.stepBackFeet;
      case FramingHint.moveCloser:
        return AppStrings.moveCloser;
      case FramingHint.moveIntoOutline:
        return AppStrings.moveIntoOutline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = framing.inside ? AppColors.success : Colors.white.withValues(alpha: 0.85);
    final hint = hintText(framing.hint);
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: framing.inside ? AppStrings.checkInOutline : (hint ?? ''),
            child: CustomPaint(painter: _OutlinePainter(view: view, color: color)),
          ),
        ),
        if (hint != null)
          Positioned(
            left: 24,
            right: 24,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
              child: Text(hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
      ],
    );
  }
}

class _OutlinePainter extends CustomPainter {
  final ScanView view;
  final Color color;

  _OutlinePainter({required this.view, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTRB(
      size.width * FramingCheck.left,
      size.height * FramingCheck.top,
      size.width * FramingCheck.right,
      size.height * FramingCheck.bottom,
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = box.center.dx;
    final h = box.height;
    double y(double share) => box.top + h * share;

    // Head
    final headR = h * 0.065;
    canvas.drawCircle(Offset(cx, y(0.075)), headR, paint);

    final body = Path();
    if (view == ScanView.front) {
      final shoulder = box.width * 0.3;
      final hip = box.width * 0.2;
      // Neck to shoulders, arms down, torso to hips, legs to feet.
      body
        ..moveTo(cx - h * 0.025, y(0.14))
        ..lineTo(cx - shoulder, y(0.19))
        ..lineTo(cx - shoulder - box.width * 0.07, y(0.5))
        ..moveTo(cx - shoulder, y(0.19))
        ..lineTo(cx - hip, y(0.5))
        ..lineTo(cx - hip * 0.6, y(0.98))
        ..moveTo(cx - h * 0.01, y(0.53))
        ..lineTo(cx - h * 0.01, y(0.98))
        ..moveTo(cx + h * 0.01, y(0.53))
        ..lineTo(cx + h * 0.01, y(0.98))
        ..moveTo(cx + h * 0.025, y(0.14))
        ..lineTo(cx + shoulder, y(0.19))
        ..lineTo(cx + shoulder + box.width * 0.07, y(0.5))
        ..moveTo(cx + shoulder, y(0.19))
        ..lineTo(cx + hip, y(0.5))
        ..lineTo(cx + hip * 0.6, y(0.98));
    } else {
      final depth = box.width * 0.12;
      // Side-on: chest at the front, back behind, one arm along the side.
      body
        ..moveTo(cx - depth * 0.4, y(0.14))
        ..quadraticBezierTo(cx - depth * 1.4, y(0.3), cx - depth, y(0.5))
        ..lineTo(cx - depth * 0.6, y(0.98))
        ..moveTo(cx + depth * 0.4, y(0.14))
        ..quadraticBezierTo(cx + depth * 1.6, y(0.28), cx + depth, y(0.5))
        ..lineTo(cx + depth * 0.7, y(0.98))
        ..moveTo(cx, y(0.2))
        ..lineTo(cx + depth * 0.3, y(0.52));
    }
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(_OutlinePainter old) => old.view != view || old.color != color;
}
