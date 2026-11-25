import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../screens/avatar_screen.dart';
import '../screens/body_scan_intro_screen.dart';
import '../screens/size_guide_screen.dart';

/// US-019: four shortcuts under the size card. Each one opens the first screen
/// of its feature. Labels are one or two words, and each tap area is at least
/// 48 by 48 dp (the icon circle is 56).
class HomeShortcuts extends StatelessWidget {
  final VoidCallback onOpenTryOn;

  const HomeShortcuts({super.key, required this.onOpenTryOn});

  static const double iconSize = 56; // tap target, above the 48 dp minimum

  @override
  Widget build(BuildContext context) {
    void push(Widget screen) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    final items = [
      (Icons.accessibility_new, AppStrings.bodyScan, () => push(const BodyScanIntroScreen())),
      (Icons.straighten, AppStrings.sizeGuide, () => push(const SizeGuideScreen())),
      (Icons.checkroom, AppStrings.tabTryOn, onOpenTryOn),
      (Icons.face_retouching_natural, AppStrings.avatar, () => push(const AvatarScreen())),
    ];
    return Row(
      children: [
        for (final item in items)
          Expanded(
            child: Semantics(
              button: true,
              label: item.$2,
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: item.$3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Container(
                        width: iconSize,
                        height: iconSize,
                        decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
                        child: Icon(item.$1, color: AppColors.blue),
                      ),
                      const SizedBox(height: 6),
                      Text(item.$2,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 12, color: AppColors.navy, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
