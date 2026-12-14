import '../constants/app_strings.dart';

/// Checks for the business account form (US-046). Each one walks the text
/// once: O(n) time, O(1) extra space.
class ShopValidators {
  ShopValidators._();

  static String? storeName(String? value) =>
      (value ?? '').trim().length < 2 ? AppStrings.enterStoreName : null;

  /// US-046 AC3: a Nepali PAN number is exactly 9 digits.
  static String? pan(String? value) {
    final text = (value ?? '').trim();
    return text.length == 9 && _allDigits(text) ? null : AppStrings.panNineDigits;
  }

  /// A Nepali mobile number: 10 digits starting with 97 or 98.
  static String? phone(String? value) {
    final text = (value ?? '').trim();
    final ok = text.length == 10 && _allDigits(text) && (text.startsWith('97') || text.startsWith('98'));
    return ok ? null : AppStrings.phoneTenDigits;
  }

  static String? address(String? value) =>
      (value ?? '').trim().length < 3 ? AppStrings.enterAddress : null;

  static bool _allDigits(String text) {
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (c < 48 || c > 57) return false; // not '0'..'9'
    }
    return true;
  }
}
