import 'length_units.dart';

/// The text sent to a tailor (US-042). Text only, never a photo or avatar.
///
/// Labels arrive already translated, so the message follows the app's
/// language and this stays plain Dart that the tests can run. O(n) in the
/// number of chosen measurements.
class TailorMessage {
  TailorMessage._();

  static String build({
    required String heading,
    required String nameLabel,
    required String name,
    required String dateLabel,
    required String date,
    required String unitsLabel,
    required LengthUnit unit,
    required List<(String label, double cm)> values,
    String? footer,
  }) {
    final lines = <String>[
      heading,
      '$nameLabel: $name',
      '$dateLabel: $date',
      '$unitsLabel: ${LengthUnits.symbol(unit)}',
      '',
      for (final (label, cm) in values) '$label: ${LengthUnits.format(cm, unit)}',
      if (footer != null) ...['', footer],
    ];
    return lines.join('\n');
  }
}
