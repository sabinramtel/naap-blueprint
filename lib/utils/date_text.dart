import 'package:flutter/services.dart';

/// US-011: the date of birth is typed as DD/MM/YYYY.
/// The user types only digits and the slashes are put in for them.
class DateText {
  DateText._();

  static const int length = 10; // "14/01/2005"

  /// "14012005" or "14/01/2005" -> "14/01/2005". Keeps at most 8 digits.
  static String format(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    final d = digits.length > 8 ? digits.substring(0, 8) : digits;
    final out = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 2 || i == 4) out.write('/');
      out.write(d[i]);
    }
    return out.toString();
  }

  /// "14/01/2005" -> 14 January 2005. Null if the text is not complete
  /// or the day does not exist (31/02/2005, 00/01/2005, 14/13/2005).
  static DateTime? parse(String text) {
    final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text);
    if (m == null) return null;
    final day = int.parse(m.group(1)!);
    final month = int.parse(m.group(2)!);
    final year = int.parse(m.group(3)!);
    if (month < 1 || month > 12 || day < 1) return null;
    final date = DateTime(year, month, day);
    // DateTime rolls 31/02 over into March, so check it stayed the same day.
    if (date.day != day || date.month != month || date.year != year) return null;
    return date;
  }

  /// 14 January 2005 -> "14/01/2005".
  static String show(DateTime d) =>
      '${_two(d.day)}/${_two(d.month)}/${d.year.toString().padLeft(4, '0')}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}

/// Puts the slashes in while the user types, so "14012005" shows as "14/01/2005".
/// Deleting works too: removing a digit also removes a slash that is no longer needed.
class DateTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = DateText.format(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
