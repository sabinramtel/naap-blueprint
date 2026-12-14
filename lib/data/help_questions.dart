class LanguageController {
  static final LanguageController instance = LanguageController._();
  LanguageController._();
  bool get isNepali => false;
}

/// US-023: common questions in English and Nepali.
class HelpQuestion {
  final String questionEn;
  final String answerEn;
  final String questionNe;
  final String answerNe;

  const HelpQuestion(this.questionEn, this.answerEn, this.questionNe, this.answerNe);

  String get question => LanguageController.instance.isNepali ? questionNe : questionEn;
  String get answer => LanguageController.instance.isNepali ? answerNe : answerEn;
}

class HelpQuestions {
  HelpQuestions._();

  static const List<HelpQuestion> all = [
    HelpQuestion(
      'How do I find my size?',
      'Tap Body scan on Home. Until the camera scan is ready, you can load sample measurements worked out from your height.',
      'मेरो साइज कसरी थाहा पाउने?',
      'गृहमा बडी स्क्यान थिच्नुहोस्। क्यामेरा स्क्यान तयार नहुँदासम्म उचाइबाट निकालिएको नमुना नाप राख्न सक्नुहुन्छ।',
    ),
    HelpQuestion(
      'How do I change my fit or styles?',
      'Open Profile, then Preferences. Home and product pages update straight away.',
      'फिट वा शैली कसरी बदल्ने?',
      'प्रोफाइलमा गएर रोजाइ खोल्नुहोस्। गृह र सामानका पेज तुरुन्तै अपडेट हुन्छन्।',
    ),
    HelpQuestion(
      'How do I switch to Nepali?',
      'Open Profile, then Language, and choose नेपाली.',
      'अंग्रेजीमा कसरी फर्कने?',
      'प्रोफाइलमा गएर भाषा खोल्नुहोस् र English छान्नुहोस्।',
    ),
    HelpQuestion(
      'Why does a product show a different size from my size card?',
      'Some brands run small or large, so we adjust the size for each brand.',
      'सामानमा देखिने साइज मेरो साइज कार्डभन्दा किन फरक छ?',
      'केही ब्रान्डको साइज सानो वा ठूलो आउँछ, त्यसैले हरेक ब्रान्डअनुसार साइज मिलाइन्छ।',
    ),
    HelpQuestion(
      'Where are my measurements kept?',
      'In this version they stay on your phone, linked to your account.',
      'मेरो नाप कहाँ राखिन्छ?',
      'यो संस्करणमा तपाईंको खातासँग जोडिएर फोनमै रहन्छ।',
    ),
    HelpQuestion(
      'I forgot my password. What do I do?',
      'On the log in screen, tap Forgot password and follow the link we send you.',
      'पासवर्ड बिर्सें। के गर्ने?',
      'लग इन स्क्रिनमा पासवर्ड बिर्सनुभयो? थिच्नुहोस् र पठाइएको लिंक खोल्नुहोस्।',
    ),
  ];

  /// AC: matching questions show as you type. One pass over the list, O(n);
  /// searches the question and answer in the current language.
  static List<HelpQuestion> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return [
      for (final h in all)
        if (h.question.toLowerCase().contains(q) || h.answer.toLowerCase().contains(q)) h,
    ];
  }
}
