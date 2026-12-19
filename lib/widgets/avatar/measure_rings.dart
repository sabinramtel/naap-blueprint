import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../utils/avatar_mesh.dart';
import '../../utils/length_units.dart';

/// US-072: rings round the avatar where I was measured, at the chest, waist
/// and hip (AC1), each with its value and unit beside it (AC2). The labels
/// use whichever unit I chose (AC4). Drawn on top of AvatarView at the same
/// angle, so the rings turn with the body.
class MeasureRings extends StatelessWidget {
  final AvatarMesh mesh;
  final double yaw;

  /// Measured girth in cm for 'chest', 'waist' and 'hip'.
  final Map<String, double> values;
  final LengthUnit unit;

  const MeasureRings({super.key, required this.mesh, required this.yaw, required this.values, required this.unit});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _RingsPainter(
          mesh: mesh,
          yaw: yaw,
          labels: {
            for (final e in values.entries) e.key: '${AppStrings.measureName(e.key)} ${LengthUnits.format(e.value, unit)}',
          },
          ring: AppColors.tape,
          text: AppColors.navy,
          background: AppColors.card,
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final AvatarMesh mesh;
  final double yaw;
  final Map<String, String> labels;
  final Color ring;
  final Color text;
  final Color background;

  _RingsPainter({
    required this.mesh,
    required this.yaw,
    required this.labels,
    required this.ring,
    required this.text,
    required this.background,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final proj = AvatarProjector(yaw: yaw, width: size.width, height: size.height, heightCm: mesh.heightCm);
    final front = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final back = Paint()
      ..color = ring.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final e in mesh.rings.entries) {
      final label = labels[e.key];
      if (label == null) continue;
      final points = [for (final p in e.value) proj.turn(p)];
      // Each short piece of the ring is solid in front of the body and faint
      // behind it: O(points).
      var rightmost = points.first;
      for (var i = 0; i < points.length; i++) {
        final a = points[i];
        final b = points[(i + 1) % points.length];
        final (ax, ay) = proj.screen(a);
        final (bx, by) = proj.screen(b);
        canvas.drawLine(Offset(ax, ay), Offset(bx, by), (a.z + b.z) >= 0 ? front : back);
        if (a.x > rightmost.x) rightmost = a;
      }

      final (x, y) = proj.screen(rightmost);
      final painter = TextPainter(
        text: TextSpan(text: label, style: TextStyle(color: text, fontSize: 12, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width * 0.45);
      final left = (x + 10).clamp(0.0, size.width - painter.width).toDouble();
      final top = y - painter.height / 2;
      final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(left - 6, top - 3, painter.width + 12, painter.height + 6),
        const Radius.circular(8),
      );
      canvas.drawRRect(box, Paint()..color = background.withValues(alpha: 0.9));
      canvas.drawLine(Offset(x, y), Offset(left - 6, y), front);
      painter.paint(canvas, Offset(left, top));
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.yaw != yaw || old.mesh != mesh || old.labels != labels;
}
