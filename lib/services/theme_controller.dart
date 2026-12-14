import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// US-060: light, dark, or follow the phone.
enum AppAppearance { light, dark, auto }

/// US-060: which colours the app uses, saved on the phone so the choice is
/// kept after a restart (AC4).
///
/// AppColors asks [isDark] for every colour, the same way AppStrings asks
/// LanguageController for the language. When the choice changes, or the
/// phone switches mode while Auto is on (AC2), every widget on screen is
/// marked for rebuild once, so the whole app switches at once (AC1).
class ThemeController extends ValueNotifier<AppAppearance> with WidgetsBindingObserver {
  ThemeController._() : super(AppAppearance.light);
  static final ThemeController instance = ThemeController._();

  static const String _key = 'naap_appearance';
  bool _observing = false;

  bool get isDark {
    switch (value) {
      case AppAppearance.light:
        return false;
      case AppAppearance.dark:
        return true;
      case AppAppearance.auto:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    }
  }

  /// Called once in main() before the first frame.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    value = AppAppearance.values.firstWhere((a) => a.name == saved, orElse: () => AppAppearance.light);
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
  }

  Future<void> change(AppAppearance appearance) async {
    if (appearance == value) return;
    value = appearance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, appearance.name);
    _rebuildEverything();
  }

  /// The phone switched between light and dark. Only matters on Auto.
  @override
  void didChangePlatformBrightness() {
    if (value != AppAppearance.auto) return;
    notifyListeners();
    _rebuildEverything();
  }

  /// Walks the widget tree once and marks each element dirty. O(number of
  /// widgets on screen), and it only runs when the appearance changes.
  void _rebuildEverything() {
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return;
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    root.visitChildren(mark);
  }
}
