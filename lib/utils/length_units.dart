/// The two units a person can read their measurements in (US-039).
enum LengthUnit { cm, inch }

/// Turns stored centimetres into what the screen shows, and typed text back
/// into centimetres. Values are always saved in cm, so switching units never
/// changes the saved number. Every method is O(1).
class LengthUnits {
  LengthUnits._();

  static const double cmPerInch = 2.54;

  static String symbol(LengthUnit unit) => unit == LengthUnit.cm ? 'cm' : 'in';

  /// The number on its own with one decimal place: 94.5 cm reads "94.5" in cm
  /// and "37.2" in inches.
  static String number(double cm, LengthUnit unit) =>
      (unit == LengthUnit.cm ? cm : cm / cmPerInch).toStringAsFixed(1);

  /// The number with its unit, for example "37.2 in".
  static String format(double cm, LengthUnit unit) => '${number(cm, unit)} ${symbol(unit)}';

  /// Reads a typed value back into centimetres, or null when it isn't a number.
  ///
  /// When the text still matches how [originalCm] was shown, the original is
  /// returned untouched. That keeps the round trip exact: 94.5 cm shown as
  /// "37.2 in" and saved unchanged stays 94.5 cm, not 94.49 cm.
  static double? parse(String text, LengthUnit unit, {double? originalCm}) {
    final cleaned = text.trim().replaceAll(',', '.');
    final value = double.tryParse(cleaned);
    if (value == null) return null;
    if (originalCm != null && double.tryParse(number(originalCm, unit)) == value) return originalCm;
    final cm = unit == LengthUnit.cm ? value : value * cmPerInch;
    return (cm * 10).roundToDouble() / 10; // nearest millimetre
  }
}
