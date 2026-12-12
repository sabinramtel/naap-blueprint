import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/length_units.dart';

/// Remembers whether measurements are shown in cm or inches (US-039).
///
/// One setting for the whole app, so every screen that listens to [unit]
/// switches together, and it is saved so the app reopens with the same choice.
class UnitStore {
  UnitStore._();
  static final UnitStore instance = UnitStore._();

  static const String _key = 'naap_length_unit';

  final ValueNotifier<LengthUnit> unit = ValueNotifier<LengthUnit>(LengthUnit.cm);
  bool _loaded = false;

  /// Reads the saved choice once. Screens call it in initState; later calls return at once.
  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    unit.value = prefs.getString(_key) == 'in' ? LengthUnit.inch : LengthUnit.cm;
    _loaded = true;
  }

  Future<void> change(LengthUnit next) async {
    unit.value = next;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, next == LengthUnit.inch ? 'in' : 'cm');
  }
}
