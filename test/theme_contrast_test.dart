import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:naap/constants/app_colors.dart';
import 'package:naap/services/theme_controller.dart';

/// WCAG contrast ratio between two colours: 1 (none) to 21 (black on white).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final appearance in [AppAppearance.light, AppAppearance.dark]) {
    test('US-060 AC3: text meets WCAG AA (4.5 to 1) in ${appearance.name} mode', () {
      ThemeController.instance.value = appearance;
      final texts = [AppColors.navy, AppColors.textPrimary, AppColors.textSecondary, AppColors.blue, AppColors.error];
      final backgrounds = [AppColors.background, AppColors.card];
      for (final t in texts) {
        for (final b in backgrounds) {
          expect(contrast(t, b), greaterThanOrEqualTo(4.5), reason: '$t on $b');
        }
      }
      expect(contrast(AppColors.onBlue, AppColors.blue), greaterThanOrEqualTo(4.5));
    });
  }
}
