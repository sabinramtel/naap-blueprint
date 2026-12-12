import '../services/language_controller.dart';

/// US-041: how each measurement is taken with a tape, in English and Nepali.
/// One or two sentences each, shown under the picture in the information sheet.
class MeasureGuides {
  MeasureGuides._();

  static String _t(String en, String ne) => LanguageController.instance.isNepali ? ne : en;

  static String howTo(String key) => switch (key) {
        'height' => _t(
            "Stand barefoot with your back and heels against a wall. Mark the top of your head and measure from the floor to the mark.",
            "खाली खुट्टा, ढाड र कुर्कुच्चा भित्तामा टाँसेर उभिनुहोस्। टाउकोको माथि चिन्ह लगाएर भुइँदेखि चिन्हसम्म नाप्नुहोस्।"),
        'chest' => _t(
            "Wrap the tape around the fullest part of your chest, under your arms. Keep it level and breathe out normally.",
            "काखीमुनि छातीको सबैभन्दा फराकिलो भागमा टेप घुमाउनुहोस्। टेप सिधा राखेर सामान्य सास छोड्नुहोस्।"),
        'waist' => _t(
            "Wrap the tape around your natural waist, the narrowest part above your belly button. Keep one finger under the tape.",
            "नाभिमाथि कम्मरको सबैभन्दा साँघुरो भागमा टेप घुमाउनुहोस्। टेपमुनि एउटा औंला अट्ने गरी राख्नुहोस्।"),
        'hip' => _t(
            "Stand with your feet together and wrap the tape around the widest part of your hips and seat.",
            "खुट्टा जोडेर उभिनुहोस् र हिपको सबैभन्दा फराकिलो भागमा टेप घुमाउनुहोस्।"),
        'shoulder' => _t(
            "Measure across your back from the tip of one shoulder to the tip of the other.",
            "ढाडपट्टि एउटा काँधको टुप्पोदेखि अर्को काँधको टुप्पोसम्म नाप्नुहोस्।"),
        'sleeve' => _t(
            "With your arm hanging straight, measure from the tip of your shoulder down to your wrist bone.",
            "हात सिधा झुन्ड्याएर काँधको टुप्पोदेखि नाडीको हड्डीसम्म नाप्नुहोस्।"),
        'inseam' => _t(
            "Measure from the top of your inner leg down to your ankle bone, standing straight with feet slightly apart.",
            "खुट्टा अलिकति फैलाएर सिधा उभिनुहोस् र भित्री खुट्टाको माथिदेखि गोलीगाँठोसम्म नाप्नुहोस्।"),
        _ => '',
      };
}
