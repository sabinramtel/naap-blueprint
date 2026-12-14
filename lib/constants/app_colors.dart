import 'package:flutter/material.dart';

import '../services/theme_controller.dart';

/// All app colours live here. If the Figma design changes, change it here
/// and every screen follows.
///
/// US-060: each colour has a light and a dark version, and ThemeController
/// decides which one is used. Every text colour in dark mode has a contrast
/// of at least 4.5 to 1 with the backgrounds it sits on (WCAG AA, AC3); the
/// numbers are checked in test/theme_contrast_test.dart.
class AppColors {
  AppColors._();

  static bool get _dark => ThemeController.instance.isDark;

  /// Headings and dark text. Light in dark mode.
  static Color get navy => _dark ? const Color(0xFFE2E8F0) : const Color(0xFF0B1E3F);

  /// The brand's dark navy for backgrounds with white text on top. The same in both modes.
  static const Color brandNavy = Color(0xFF0B1E3F);

  /// The brand blue for gradients with white text on top. The same in both modes.
  static const Color brandBlue = Color(0xFF2563EB);

  static Color get blue => _dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

  /// Text and icons on a blue button.
  static Color get onBlue => _dark ? const Color(0xFF0B1220) : Colors.white;

  static Color get blueSoft => _dark ? const Color(0xFF172554) : const Color(0xFFE4ECFE);
  static const Color tape = Color(0xFFFBBF24);
  static Color get background => _dark ? const Color(0xFF0B1220) : const Color(0xFFF4F7FC);
  static Color get card => _dark ? const Color(0xFF162032) : Colors.white;
  static Color get textPrimary => _dark ? const Color(0xFFE2E8F0) : const Color(0xFF0B1E3F);
  static Color get textSecondary => _dark ? const Color(0xFF94A3B8) : const Color(0xFF4A5A77);
  static Color get border => _dark ? const Color(0xFF334155) : const Color(0xFFE0E7F1);
  static Color get error => _dark ? const Color(0xFFF87171) : const Color(0xFFC43D2B);
  static Color get success => _dark ? const Color(0xFF34D399) : const Color(0xFF0E9F6E);
}
