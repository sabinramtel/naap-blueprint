import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../utils/fit_map.dart';

/// US-064: how a size fits each body area. Each area has a bar from Tight to
/// Loose with a marker that slides when the size changes (AC3), and the fit
/// in words with the room left, so it reads without colour (AC2, AC4).
class FitBars extends StatelessWidget {
  final List<AreaResult> areas;

  const FitBars({super.key, required this.areas});

  /// Where the marker sits on the bar, 0 to 1: -4 cm of room or less is the
  /// far left, 12 cm or more the far right. O(1).
  static double position(double roomCm) => ((roomCm + 4) / 16).clamp(0.0, 1.0).toDouble();

  static String word(AreaFit fit) => switch (fit) {
        AreaFit.tight => AppStrings.fitTight,
        AreaFit.snug => AppStrings.fitSnug,
        AreaFit.good => AppStrings.fitGood,
        AreaFit.loose => AppStrings.fitLoose,
      };

  static Color colour(AreaFit fit) => switch (fit) {
        AreaFit.tight => AppColors.error,
        AreaFit.snug => AppColors.tape,
        AreaFit.good => AppColors.success,
        AreaFit.loose => AppColors.blue,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in areas) _bar(a),
      ],
    );
  }

  Widget _bar(AreaResult a) {
    final room = a.roomCm;
    final roomText = room >= 0 ? AppStrings.roomLeft(room.toStringAsFixed(1)) : AppStrings.tooSmallBy((-room).toStringAsFixed(1));
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Semantics(
        label: '${AppStrings.measureName(a.area)}: ${word(a.fit)}, $roomText',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(AppStrings.measureName(a.area), style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy)),
                const Spacer(),
                Text(word(a.fit), style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
              ],
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, box) => SizedBox(
                height: 14,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Four zones, Tight to Loose.
                    Positioned.fill(
                      top: 4,
                      bottom: 4,
                      child: Row(
                        children: [
                          for (final f in AreaFit.values)
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: colour(f).withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // AC3: the marker slides to its new place when the size changes.
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: position(room)),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => Positioned(
                        left: (box.maxWidth - 14) * t,
                        top: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: colour(a.fit),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.card, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(roomText, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
