import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../services/theme_controller.dart';

/// US-060: Profile > Appearance. Light, Dark, or Auto to follow the phone.
class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  String _label(AppAppearance a) {
    switch (a) {
      case AppAppearance.light:
        return AppStrings.appearanceLight;
      case AppAppearance.dark:
        return AppStrings.appearanceDark;
      case AppAppearance.auto:
        return AppStrings.appearanceAuto;
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = ThemeController.instance.value;
    // Plain list tiles with a radio icon, so this works on every Flutter version.
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.appearance)),
      body: ListView(
        children: [
          for (final a in AppAppearance.values)
            ListTile(
              selected: a == current,
              leading: Icon(a == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Text(_label(a)),
              subtitle: a == AppAppearance.auto ? Text(AppStrings.appearanceAutoHelp) : null,
              onTap: () async {
                await ThemeController.instance.change(a);
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
    );
  }
}
