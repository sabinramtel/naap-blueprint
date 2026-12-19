import '../models/family_member.dart';
import '../services/language_controller.dart';

/// Every piece of text the user sees, in English and Nepali (US-016).
///
/// Each getter returns the text for the language chosen in
/// LanguageController, so screens use `Text(AppStrings.logIn)` without `const`.
/// Size labels (S, M, L, 32) and units (cm) are never translated.
class AppStrings {
  AppStrings._();

  static String _t(String en, String ne) => LanguageController.instance.isNepali ? ne : en;

  static const String appName = "NAAP";
  static const String appNameNepali = "नाप";
  static String get fromTeam => _t("from Team NAAP", "टिम नापबाट");
  static String get measure => _t("measure", "नाप");

  // Onboarding (US-009)
  static List<String> get onboardingTitles => [
    _t("Know your size from two photos", "दुई फोटोबाट आफ्नो साइज थाहा पाउनुहोस्"),
    _t("See clothes on your own avatar", "आफ्नै अवतारमा लुगा हेर्नुहोस्"),
    _t("Buy the size that fits", "मिल्ने साइज मात्र किन्नुहोस्"),
  ];
  static List<String> get onboardingBodies => [
    _t("Stand in front of your phone camera. NAAP turns two photos into your body measurements.",
        "फोनको क्यामेरा अगाडि उभिनुहोस्। नापले दुई फोटोबाट तपाईंको शरीरको नाप निकाल्छ।"),
    _t("Your measurements build an avatar, so you can check how clothes sit before you buy.",
        "तपाईंको नापबाट अवतार बन्छ, त्यसैले किन्नुअघि लुगा कस्तो देखिन्छ हेर्न सक्नुहुन्छ।"),
    _t("Every item shows the size that matches you, so you guess less and return less.",
        "हरेक सामानमा तपाईंलाई मिल्ने साइज देखिन्छ, त्यसैले अनुमान र फिर्ता दुवै कम हुन्छ।"),
  ];
  static String get next => _t("Next", "अर्को");
  static String get skip => _t("Skip", "छोड्नुहोस्");
  static String get getStarted => _t("Get started", "सुरु गरौं");

  // Sign up / log in (US-001 to US-004)
  static String get createAccount => _t("Create account", "खाता बनाउनुहोस्");
  static String get createYourAccount => _t("Create your account", "आफ्नो खाता बनाउनुहोस्");
  static String get measurementsPrivate =>
      _t("Your measurements stay private to you.", "तपाईंको नाप तपाईंसँग मात्र रहन्छ।");
  static String get orWithEmail => _t("or with email", "वा इमेलबाट");
  static String get welcomeBack => _t("Welcome back", "फेरि स्वागत छ");
  static String get logInToSee => _t("Log in to see your sizes.", "आफ्नो साइज हेर्न लग इन गर्नुहोस्।");
  static String get logIn => _t("Log in", "लग इन");
  static String get fullName => _t("Full name", "पूरा नाम");
  static String get email => _t("Email", "इमेल");
  static String get password => _t("Password", "पासवर्ड");
  static String get passwordRule =>
      _t("Use 8 or more characters with at least one number.", "कम्तीमा एउटा अंकसहित ८ वा बढी अक्षर राख्नुहोस्।");
  static String get continueWithGoogle => _t("Continue with Google", "Google बाट जारी राख्नुहोस्");
  static String get googleCancelled => _t("Google sign-in was cancelled.", "Google लग इन रद्द भयो।");
  static String get googleFailed =>
      _t("Couldn't sign in with Google. Try again or use email.", "Google बाट लग इन भएन। फेरि प्रयास गर्नुहोस् वा इमेल प्रयोग गर्नुहोस्।");
  static String get googleNoPassword => _t("You signed in with Google, so there's no NAAP password to change.",
      "तपाईं Google बाट लग इन हुनुभएको छ, त्यसैले फेर्ने नाप पासवर्ड छैन।");
  static String get weakPassword =>
      _t("That password is too easy to guess. Try a longer one.", "यो पासवर्ड सजिलै अनुमान हुन्छ। अझ लामो राख्नुहोस्।");
  static String get needInternet =>
      _t("You need an internet connection for this.", "यसका लागि इन्टरनेट चाहिन्छ।");
  static String get accountDisabled =>
      _t("This account has been turned off. Contact the NAAP team.", "यो खाता बन्द गरिएको छ। नाप टोलीलाई सम्पर्क गर्नुहोस्।");
  static String get somethingWentWrong => _t("Something went wrong. Please try again.", "केही गडबड भयो। फेरि प्रयास गर्नुहोस्।");
  static String get haveAccount => _t("I already have an account", "मेरो खाता पहिले नै छ");
  static String get noAccount => _t("Create a new account", "नयाँ खाता बनाउनुहोस्");
  static String get emailTaken => _t("This email already has an account.", "यो इमेलमा पहिले नै खाता छ।");
  static String get goToLogin => _t("Log in instead", "लग इन गर्नुहोस्");
  static String get wrongCredentials => _t("Email or password is incorrect.", "इमेल वा पासवर्ड मिलेन।");
  static String tooManyTries(String wait) =>
      _t("Too many tries. Try again in $wait.", "धेरै पटक प्रयास भयो। $wait पछि फेरि प्रयास गर्नुहोस्।");
  static String get enterPassword => _t("Enter your password.", "पासवर्ड लेख्नुहोस्।");
  static String get forgotPassword => _t("Forgot password?", "पासवर्ड बिर्सनुभयो?");
  static String get resetYourPassword => _t("Reset your password", "पासवर्ड रिसेट गर्नुहोस्");
  static String get resetIntro =>
      _t("Enter your email and we'll send you a link.", "इमेल लेख्नुहोस्, हामी लिंक पठाउँछौं।");
  static String get sendLink => _t("Send link", "लिंक पठाउनुहोस्");
  static String get resetSentMessage => _t(
      "If an account exists for this email, we've sent a link to reset the password. The link works once, for one hour. Check your spam folder too.",
      "यो इमेलमा खाता भए पासवर्ड रिसेट गर्ने लिंक पठाइएको छ। लिंक एक घण्टाभित्र एक पटक मात्र चल्छ। स्पाम फोल्डर पनि हेर्नुहोस्।");
  static String get resetExpired =>
      _t("This reset link has expired. Ask for a new one.", "यो रिसेट लिंकको समय सकियो। नयाँ लिंक माग्नुहोस्।");
  static String get chooseNewPassword => _t("Choose a new password", "नयाँ पासवर्ड छान्नुहोस्");
  static String get passwordChangedLogIn =>
      _t("Password changed. Log in with your new password.", "पासवर्ड फेरियो। नयाँ पासवर्डले लग इन गर्नुहोस्।");
  static String get newPassword => _t("New password", "नयाँ पासवर्ड");
  static String get confirmPassword => _t("Confirm new password", "नयाँ पासवर्ड फेरि लेख्नुहोस्");
  static String get passwordsDontMatch => _t("Passwords do not match", "पासवर्ड मिलेन");
  static String get passwordChanged => _t("Password changed", "पासवर्ड फेरियो");

  // Form checks (validators.dart)
  static String get enterEmail => _t("Enter your email.", "इमेल लेख्नुहोस्।");
  static String get invalidEmail =>
      _t("Enter a valid email, like name@example.com.", "सही इमेल लेख्नुहोस्, जस्तै name@example.com।");
  static String get passwordTooShort => _t("Use at least 8 characters.", "कम्तीमा ८ अक्षर राख्नुहोस्।");
  static String get passwordNeedsNumber => _t("Add at least one number.", "कम्तीमा एउटा अंक राख्नुहोस्।");
  static String get enterName => _t("Enter your name.", "आफ्नो नाम लेख्नुहोस्।");
  static String get nameTooShort => _t("Name looks too short.", "नाम धेरै छोटो भयो।");

  // Verification (US-007)
  static String get verifyBanner => _t("Check your inbox to verify your email.", "इमेल पुष्टि गर्न इनबक्स हेर्नुहोस्।");
  static String get resendEmail => _t("Resend email", "इमेल फेरि पठाउनुहोस्");
  static String resendIn(int seconds) => _t("Resend in ${seconds}s", "$seconds सेकेन्डपछि फेरि पठाउनुहोस्");
  static String get iveVerified => _t("I've verified", "पुष्टि गरें");
  static String get notVerifiedYet => _t("Not verified yet. Tap the link in the email first, then try again.",
      "अझै पुष्टि भएको छैन। पहिले इमेलको लिंक थिच्नुहोस्, अनि फेरि प्रयास गर्नुहोस्।");
  static String get verificationSent => _t("Verification email sent", "पुष्टि गर्ने इमेल पठाइयो");
  static String get emailVerified => _t("Email verified", "इमेल पुष्टि भयो");

  // Logout (US-006)
  static String get logOut => _t("Log out", "लग आउट");
  static String get logOutQuestion => _t("Log out of NAAP?", "नापबाट लग आउट गर्ने?");
  static String get logOutBody =>
      _t("Your measurements stay saved to your account.", "तपाईंको नाप खातामा सुरक्षित रहन्छ।");
  static String get cancel => _t("Cancel", "रद्द गर्नुहोस्");

  // Change password (US-008)
  static String get changePassword => _t("Change password", "पासवर्ड फेर्नुहोस्");
  static String get currentPassword => _t("Current password", "हालको पासवर्ड");
  static String get enterCurrentPassword => _t("Enter your current password.", "हालको पासवर्ड लेख्नुहोस्।");
  static String get differentPassword =>
      _t("Use a different password from your current one.", "हालको भन्दा फरक पासवर्ड राख्नुहोस्।");
  static String get wrongCurrentPassword => _t("Your current password is not right.", "हालको पासवर्ड मिलेन।");
  static String get logInAgain => _t("Please log in again.", "कृपया फेरि लग इन गर्नुहोस्।");
  static String get save => _t("Save", "सेभ गर्नुहोस्");

  // Profile setup (US-011)
  static String get aboutYou => _t("Tell us about you", "आफ्नो बारेमा बताउनुहोस्");
  static String get dateOfBirth => _t("Date of birth", "जन्म मिति");
  static String get pickDateOfBirth => _t("Pick your date of birth.", "जन्म मिति छान्नुहोस्।");
  static String get tapToChoose => _t("Tap to choose", "छान्न थिच्नुहोस्");
  static const String dateHint = "DD/MM/YYYY";
  static String get invalidDate =>
      _t("That date doesn't exist. Type it as DD/MM/YYYY.", "यो मिति मिलेन। दिन/महिना/वर्ष (DD/MM/YYYY) मा लेख्नुहोस्।");
  static String get futureDate =>
      _t("Your date of birth can't be in the future.", "जन्म मिति भविष्यको हुन सक्दैन।");
  static String get openCalendar => _t("Open calendar", "क्यालेन्डर खोल्नुहोस्");
  static String get addPhoto => _t("Add photo (optional)", "फोटो थप्नुहोस् (चाहेमा)");
  static String get photoError =>
      _t("Could not open your photos. You can add one later.", "फोटो खोल्न सकिएन। पछि थप्न सक्नुहुन्छ।");
  static String get underAge => _t("NAAP is for users aged 18 and over.", "नाप १८ वर्ष वा माथिकालाई मात्र हो।");
  static String get continueText => _t("Continue", "जारी राख्नुहोस्");
  static String get editProfile => _t("Edit profile", "प्रोफाइल बदल्नुहोस्");
  static List<String> get monthNames => LanguageController.instance.isNepali
      ? const ['जनवरी', 'फेब्रुअरी', 'मार्च', 'अप्रिल', 'मे', 'जुन', 'जुलाई', 'अगस्ट', 'सेप्टेम्बर', 'अक्टोबर', 'नोभेम्बर', 'डिसेम्बर']
      : const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  // Height (US-012). "cm" stays the same in both languages.
  static String get howTall => _t("How tall are you?", "तपाईंको उचाइ कति हो?");
  static String get heightHelp =>
      _t("Your height sets the scale for photo measurements.", "फोटोबाट नाप लिँदा तपाईंको उचाइलाई आधार मानिन्छ।");
  static String get heightOutOfRange => _t("Please check your height. It should be between 100 cm and 230 cm.",
      "उचाइ फेरि हेर्नुहोस्। यो 100 cm देखि 230 cm बीच हुनुपर्छ।");
  static String get height => _t("Height", "उचाइ");
  static String get editHeight => _t("Edit height", "उचाइ बदल्नुहोस्");
  static String get notSet => _t("Not set", "राखिएको छैन");
  static String get tapToType => _t("tap to type", "लेख्न थिच्नुहोस्");
  static String get typeYourHeight => _t("Type your height", "उचाइ लेख्नुहोस्");
  static const String centimetres = "cm";
  static const String feetInches = "ft / in";

  // Setup steps (Sprint 2)
  static String stepOf(int step, int total) => _t("Step $step of $total", "चरण $step / $total");

  // Language (US-016). Each option is written in its own language on purpose.
  static String get chooseLanguage => _t("Choose your language", "भाषा छान्नुहोस्");
  static String get languageHelp =>
      _t("You can change this later in Profile.", "यो पछि प्रोफाइलबाट बदल्न सक्नुहुन्छ।");
  static String get language => _t("Language", "भाषा");
  static const String english = "English";
  static const String nepali = "नेपाली";

  // Fit (US-013)
  static String get howDoYouLikeFit => _t("How do you like your clothes to fit?", "लुगा कस्तो फिट मन पर्छ?");
  static String get fitHelp => _t("We use this when we suggest a size. Regular is chosen if you skip.",
      "साइज सुझाउँदा यसलाई हेरिन्छ। छोड्नुभयो भने रेगुलर राखिन्छ।");
  static String get fit => _t("Fit", "फिट");
  static String get fitSlim => _t("Slim", "स्लिम");
  static String get fitRegular => _t("Regular", "रेगुलर");
  static String get fitRelaxed => _t("Relaxed", "खुकुलो");
  static String get fitSlimHelp => _t("Close to the body", "शरीरमा टाँसिएको");
  static String get fitRegularHelp => _t("Not tight, not loose", "न टाइट, न खुकुलो");
  static String get fitRelaxedHelp => _t("Extra room to move", "चल्न सजिलो, अलि खुकुलो");

  // Styles (US-014)
  static String get whatDoYouWear => _t("What do you like to wear?", "तपाईं कस्तो लुगा लगाउन रुचाउनुहुन्छ?");
  static String get stylesHelp =>
      _t("Pick as many as you like, or none.", "जति मन लाग्छ छान्नुहोस्, वा कुनै पनि नछान्नुहोस्।");
  static String get styles => _t("Styles", "शैली");
  static String get styleCasual => _t("Casual", "क्यासुअल");
  static String get styleFormal => _t("Office and formal", "अफिस र फर्मल");
  static String get styleEthnic => _t("Ethnic", "परम्परागत");
  static String get styleSporty => _t("Sporty", "खेलकुद");
  static String get styleStreet => _t("Streetwear", "स्ट्रिटवेयर");
  static String get styleMinimal => _t("Minimal", "सादा");
  static String get noneChosen => _t("None chosen", "केही छानिएको छैन");

  // Brands (US-015)
  static String get whichBrands => _t("Which brands do you buy?", "कुन ब्रान्ड किन्नुहुन्छ?");
  static String get brandsHelp =>
      _t("Their size charts show first in the size guide.", "साइज गाइडमा यिनको साइज चार्ट पहिले देखिन्छ।");
  static String get searchBrands => _t("Search brands", "ब्रान्ड खोज्नुहोस्");
  static String get brands => _t("Brands", "ब्रान्ड");
  static String continueWithCount(int n) => _t("Continue ($n selected)", "जारी राख्नुहोस् ($n छानियो)");
  static String get cantFindIt => _t("Can't find it?", "भेटिएन?");
  static String get requestBrand => _t("Request a brand", "ब्रान्ड थप्न अनुरोध");
  static String get brandName => _t("Brand name", "ब्रान्डको नाम");
  static String get send => _t("Send", "पठाउनुहोस्");
  static String brandRequested(String name) =>
      _t("Thanks. We'll look at adding $name.", "धन्यवाद। $name थप्ने बारे हेर्नेछौं।");
  static String get noBrandsMatch => _t("No brands match your search.", "खोजसँग मिल्ने ब्रान्ड भेटिएन।");

  // Size guide
  static String get sizeGuide => _t("Size guide", "साइज गाइड");
  static String get yourBrands => _t("Your brands", "तपाईंका ब्रान्ड");
  static String get otherBrands => _t("Other brands", "अरू ब्रान्ड");
  static String get runsSmall => _t("Runs small", "साइज सानो आउँछ");
  static String get runsLarge => _t("Runs large", "साइज ठूलो आउँछ");
  static String get trueToSize => _t("True to size", "साइज ठीक आउँछ");

  // Main tabs (US-018)
  static String get tabHome => _t("Home", "गृह");
  static String get tabExplore => _t("Explore", "खोज्नुहोस्");
  static String get tabTryOn => _t("Try-On", "लगाएर हेर्नुहोस्");
  static String get tabSaved => _t("Saved", "सेभ गरिएका");
  static String get tabProfile => _t("Profile", "प्रोफाइल");
  static String get comingSoon => _t("Coming in a later sprint.", "पछिको स्प्रिन्टमा आउँदैछ।");

  // Home (US-017, US-020, US-022)
  static String hi(String name) => _t("Hi, $name", "नमस्ते, $name");
  static String get yourSizes => _t("Your sizes", "तपाईंको साइज");
  static String get tops => _t("Tops", "माथिल्लो लुगा");
  static String get jeans => _t("Jeans", "जिन्स");
  static String get dresses => _t("Dresses", "ड्रेस");
  static String fitLabel(String fit) => _t("$fit fit", "$fit फिट");
  static String get sampleNote =>
      _t("Based on sample measurements. Do a body scan for your real sizes.", "नमुना नापमा आधारित। सही साइजका लागि बडी स्क्यान गर्नुहोस्।");
  static String get seeAllMeasurements => _t("See all measurements", "सबै नाप हेर्नुहोस्");
  static String get noScanTitle => _t("Find your size", "आफ्नो साइज पत्ता लगाउनुहोस्");
  static String get noScanBody =>
      _t("Take two photos and we'll work out your measurements.", "दुई फोटो खिच्नुहोस्, हामी तपाईंको नाप निकाल्छौं।");
  static String get startBodyScan => _t("Start body scan", "बडी स्क्यान सुरु गर्नुहोस्");
  static String get pickedForYou => _t("Picked for you", "तपाईंका लागि छानिएका");
  static String get popularNow => _t("Popular now", "अहिले लोकप्रिय");
  static String get youreOffline =>
      _t("You're offline. Showing your saved sizes.", "इन्टरनेट छैन। सेभ गरिएको साइज देखाउँदै।");
  static String get yourSize => _t("Your size", "तपाईंको साइज");
  static String get scanToSeeSize => _t("Scan your body to see your size", "साइज हेर्न बडी स्क्यान गर्नुहोस्");
  static String get sizes => _t("Sizes", "साइजहरू");
  static String price(int npr) => _t("Rs $npr", "रु $npr");

  // Measurements screen (US-017). Units stay in cm.
  static String get measurements => _t("Measurements", "नाप");
  static String get chest => _t("Chest", "छाती");
  static String get waist => _t("Waist", "कम्मर");
  static String get hip => _t("Hip", "हिप");
  static String get shoulder => _t("Shoulder", "काँध");
  static String get inseam => _t("Inside leg", "भित्री खुट्टा");
  static String get sleeve => _t("Sleeve", "बाहुला");
  static String measuredOn(String date) => _t("Measured on $date", "$date मा नापिएको");

  // Shortcuts (US-019)
  static String get bodyScan => _t("Body scan", "बडी स्क्यान");
  static String get avatar => _t("Avatar", "अवतार");
  static String get scanComingBody => _t(
      "The camera scan is built in a later sprint. For now you can load sample measurements worked out from your height.",
      "क्यामेरा स्क्यान पछिको स्प्रिन्टमा बन्छ। अहिलेलाई तपाईंको उचाइबाट निकालिएको नमुना नाप राख्न सक्नुहुन्छ।");
  static String get useSampleMeasurements => _t("Use sample measurements (demo)", "नमुना नाप राख्नुहोस् (डेमो)");
  static String get avatarComing =>
      _t("Your 3D avatar is built in a later sprint.", "तपाईंको 3D अवतार पछिको स्प्रिन्टमा बन्छ।");

  // Notifications (US-021)
  static String get notifications => _t("Notifications", "सूचनाहरू");
  static String unreadCount(int n) => _t("Notifications, $n unread", "सूचनाहरू, $n नपढिएको");
  static String get unread => _t("Unread", "नपढिएको");
  static String get noNotifications => _t("No notifications yet.", "अहिलेसम्म कुनै सूचना छैन।");
  static String priceDropTitle(String item) => _t("Price drop on $item", "$item को मूल्य घट्यो");
  static String get priceDropBody =>
      _t("An item you saved is cheaper now.", "तपाईंले सेभ गरेको सामान अहिले सस्तो भयो।");
  static String backInStockTitle(String item) => _t("$item is back in stock", "$item फेरि उपलब्ध छ");
  static String get backInStockBody =>
      _t("Your size is available again.", "तपाईंको साइज फेरि उपलब्ध भयो।");
  static String get newArrivalTitle => _t("New arrivals in your style", "तपाईंको शैलीमा नयाँ लुगा");
  static String get newArrivalBody =>
      _t("We added clothes that match what you like.", "तपाईंलाई मन पर्ने खालका नयाँ लुगा थपिएका छन्।");
  static String minutesAgo(int n) => _t("$n min ago", "$n मिनेट अघि");
  static String hoursAgo(int n) => _t("$n h ago", "$n घण्टा अघि");
  static String daysAgo(int n) => _t("$n d ago", "$n दिन अघि");

  static String get scanPhotoBlurry =>
      _t("This photo looks blurry. Tap Retake to take a clearer shot.",
          "यो फोटो धमिलो देखिन्छ। स्पष्ट फोटो खिच्न फेरि थिच्नुहोस्।");
  static String get enterManually => _t("Enter measurements by hand", "नाप हातैले राख्नुहोस्");

  // Page dots, shared by welcome screens, Home guide, banner and size cards
  static String pageOf(int page, int total) => _t("Page $page of $total", "पृष्ठ $page / $total");

  // Help and feedback (US-023)
  static String get helpAndFeedback => _t("Help and feedback", "सहयोग र सुझाव");
  static String get commonQuestions => _t("Common questions", "धेरै सोधिने प्रश्न");
  static String get searchHelp => _t("Search questions", "प्रश्न खोज्नुहोस्");
  static String get noHelpMatch => _t("No questions match your search.", "खोजसँग मिल्ने प्रश्न भेटिएन।");
  static String get sendFeedback => _t("Send us feedback", "सुझाव पठाउनुहोस्");
  static String get feedbackHint =>
      _t("Tell us what went wrong or what you'd like to see.", "के बिग्रियो वा के थप्न चाहनुहुन्छ, लेख्नुहोस्।");
  static String get feedbackThanks =>
      _t("Thank you. Your feedback helps us make NAAP better.", "धन्यवाद। तपाईंको सुझावले नाप अझ राम्रो बनाउँछ।");
  static String get replayGuide => _t("Show the Home guide again", "गृह गाइड फेरि हेर्नुहोस्");

  // Home guide (US-027)
  static List<String> get guideTitles => [bodyScan, tabTryOn, sizeGuide];
  static List<String> get guideBodies => [
    _t("Tap Body scan under your sizes to measure yourself from two photos.",
        "दुई फोटोबाट आफूलाई नाप्न साइज मुनिको बडी स्क्यान थिच्नुहोस्।"),
    _t("Use the Try-On tab at the bottom to see clothes on your avatar.",
        "अवतारमा लुगा हेर्न तलको लगाएर हेर्नुहोस् ट्याब प्रयोग गर्नुहोस्।"),
    _t("Tap Size guide on Home to see how each brand's sizes run.",
        "हरेक ब्रान्डको साइज कस्तो आउँछ हेर्न गृहमा साइज गाइड थिच्नुहोस्।"),
  ];
  static String get gotIt => _t("Got it", "बुझें");

  // Home banner (US-025)
  static String get promoNewTitle => _t("New this week", "यो हप्ता नयाँ");
  static String get promoNewBody => _t("Fresh arrivals picked for your size", "तपाईंको साइजका नयाँ लुगा");
  static String get promoEthnicTitle => _t("Festival wear", "चाडपर्वको पहिरन");
  static String get promoEthnicBody => _t("Kurtas and dresses for the season", "यो सिजनका कुर्ता र ड्रेस");
  static String get promoSportTitle => _t("Gym ready", "जिमका लागि तयार");
  static String get promoSportBody => _t("Training wear that moves with you", "सजिलै चल्ने खेलकुद पहिरन");

  // Profile tab
  static String get preferences => _t("Preferences", "रोजाइ");
  static String get account => _t("Account", "खाता");
  static String bornOn(String date) => _t("Born $date", "जन्म $date");
  static String get dateNotSet => _t("Date of birth not set", "जन्म मिति राखिएको छैन");
  static String get sprintNote => _t("Explore, Try-On and Saved arrive in later sprints.",
      "खोज्नुहोस्, लगाएर हेर्नुहोस् र सेभ गरिएका पछिको स्प्रिन्टमा आउँछन्।");

  // Body scan (Sprint 3, US-028 to US-035)
  static String get scanIntroBody => _t(
      "Take a front photo and a side photo. NAAP works out your measurements on your phone in under a minute.",
      "अगाडिबाट र छेउबाट एउटा-एउटा फोटो खिच्नुहोस्। नापले एक मिनेटभित्र तपाईंको फोनमै नाप निकाल्छ।");
  static String get scanTipsTitle => _t("Before you start", "सुरु गर्नुअघि");
  static String get tipWearTitle => _t("Wear fitted clothes", "शरीरमा मिल्ने लुगा लगाउनुहोस्");
  static String get tipWearBody => _t("Tight tops and leggings or shorts work best. Tie long hair up.",
      "टाइट माथिल्लो लुगा र लेगिङ्स वा सर्ट राम्रो हुन्छ। लामो कपाल बाँध्नुहोस्।");
  static String get tipLightTitle => _t("Use bright, even light", "उज्यालो, बराबर प्रकाश राख्नुहोस्");
  static String get tipLightBody => _t("Face a window or a ceiling light. Avoid a bright window behind you.",
      "झ्याल वा बत्तीतिर फर्कनुहोस्। पछाडि चम्किलो झ्याल नपरोस्।");
  static String get tipDistanceTitle => _t("Stand 2 to 3 metres away", "२ देखि ३ मिटर टाढा उभिनुहोस्");
  static String get tipDistanceBody => _t("Prop your phone upright at waist height so your whole body fits.",
      "फोन कम्मरको उचाइमा ठाडो राख्नुहोस्, पूरै शरीर देखियोस्।");
  static String get openCamera => _t("Open camera", "क्यामेरा खोल्नुहोस्");
  static String get skipTips => _t("Skip tips", "सुझाव छोड्नुहोस्");

  // Camera permission (US-034)
  static String get cameraWhyTitle => _t("NAAP needs your camera", "नापलाई क्यामेरा चाहिन्छ");
  static String get cameraWhyBody => _t(
      "The camera takes two photos of you so NAAP can work out your measurements. Your phone will ask you to allow it next.",
      "नापले तपाईंको नाप निकाल्न क्यामेराले दुई फोटो खिच्छ। अब फोनले अनुमति माग्नेछ।");
  static String get cameraWhyPrivacy => _t("Photos are measured on your phone and deleted afterwards.",
      "फोटोहरू फोनमै नापिन्छन् र त्यसपछि मेटिन्छन्।");
  static String get cameraOffTitle => _t("Camera access is off", "क्यामेरा अनुमति बन्द छ");
  static String get cameraOffBody => _t(
      "To scan, open Settings, tap Permissions, then Camera, and choose Allow.",
      "स्क्यान गर्न सेटिङमा जानुहोस्, अनुमतिहरू थिच्नुहोस्, क्यामेरा छानेर अनुमति दिनुहोस्।");
  static String get openSettings => _t("Open settings", "सेटिङ खोल्नुहोस्");
  static String get manualTitle => _t("Enter your measurements", "आफ्नो नाप राख्नुहोस्");
  static String get manualSaved => _t("Measurements saved", "नाप सेभ भयो");
  static String get checkValue => _t("Check this value", "यो मान जाँच्नुहोस्");

  // Camera screen (US-028, US-030, US-031, US-032)
  static String get frontPhoto => _t("Front photo", "अगाडिको फोटो");
  static String get sidePhoto => _t("Side photo", "छेउको फोटो");
  static String get frontPhotoHint => _t("Face the camera with your arms a little away from your body.",
      "हात शरीरबाट अलिकति टाढा राखेर क्यामेरातिर फर्कनुहोस्।");
  static String get sidePhotoHint => _t("Turn to your right and stand straight.", "दायाँतिर फर्केर सिधा उभिनुहोस्।");
  static String get stepBackFeet => _t("Step back so your feet are in the frame", "खुट्टा फ्रेममा आउने गरी पछाडि सर्नुहोस्");
  static String get moveCloser => _t("Come a little closer", "अलिकति नजिक आउनुहोस्");
  static String get moveIntoOutline => _t("Move into the outline", "रेखाभित्र आउनुहोस्");
  static String get standInView => _t("Stand where the camera can see you", "क्यामेराले देख्ने ठाउँमा उभिनुहोस्");
  static String get findMoreLight => _t("Find more light", "अझ उज्यालो ठाउँ खोज्नुहोस्");
  static String get holdUpright => _t("Hold your phone upright", "फोन ठाडो राख्नुहोस्");
  static String get checkLight => _t("Enough light", "पर्याप्त उज्यालो");
  static String get checkUpright => _t("Phone upright", "फोन ठाडो");
  static String get checkInOutline => _t("Whole body in the outline", "पूरै शरीर रेखाभित्र");
  static String get holdStill => _t("Hold still", "नहल्लिनुहोस्");
  static String get takePhoto => _t("Take photo", "फोटो खिच्नुहोस्");
  static String get closeScan => _t("Close scan", "स्क्यान बन्द गर्नुहोस्");

  // Processing and results (US-028, US-035)
  static String get processingTitle => _t("Working out your measurements", "तपाईंको नाप निकाल्दै");
  static String get stepLandmarks => _t("Finding body landmarks", "शरीरका बिन्दु खोज्दै");
  static String get stepMeasuring => _t("Measuring", "नाप्दै");
  static String get stepAvatar => _t("Building the avatar", "अवतार बनाउँदै");
  static String get scanFailed => _t("We couldn't finish your scan", "स्क्यान पूरा गर्न सकिएन");
  static String get scanNoBody => _t("We couldn't find your whole body in the photos. Retake them with your feet in the frame.",
      "फोटोमा पूरै शरीर भेटिएन। खुट्टा फ्रेममा राखेर फेरि खिच्नुहोस्।");
  static String get scanTooSlow => _t("This took longer than a minute. Please try again.",
      "एक मिनेटभन्दा बढी लाग्यो। फेरि प्रयास गर्नुहोस्।");
  static String get tryAgain => _t("Try again", "फेरि प्रयास गर्नुहोस्");
  static String get retakePhotos => _t("Retake photos", "फोटो फेरि खिच्नुहोस्");
  static String get yourMeasurements => _t("Your measurements", "तपाईंको नाप");
  static String get demoData => _t("Demo data", "डेमो डाटा");
  static String get scanEstimateNote => _t("These are estimates from your photos. You can correct them by hand.",
      "यी तपाईंको फोटोबाट निकालिएको अनुमान हुन्। हातैले सच्याउन सक्नुहुन्छ।");
  static String get scanDemoNote => _t("Your body wasn't measured from the photos, so these values come from your height.",
      "फोटोबाट नाप निकालिएन, त्यसैले यी मान तपाईंको उचाइबाट हुन्।");
  static String get done => _t("Done", "सकियो");
  static String get scanHistory => _t("Scan history", "स्क्यान इतिहास");

  // My measurements (US-038)
  static String get myMeasurements => _t("My measurements", "मेरो नाप");
  static String measurementsOf(String name) => _t("$name's measurements", "$name को नाप");
  static String get noMeasurementsTitle => _t("No measurements yet", "अहिलेसम्म नाप छैन");
  static String get noMeasurementsBody => _t(
      "Scan your body with the camera, or type in values you measured with a tape.",
      "क्यामेराले बडी स्क्यान गर्नुहोस्, वा टेपले नापेका मान आफैं लेख्नुहोस्।");
  static String get enterByHand => _t("Enter by hand", "आफैं लेख्नुहोस्");
  static String get estimateNote => _t(
      "These values are estimates. Tap a name to see how it is measured, or the pencil to correct it.",
      "यी मान अनुमान हुन्। कसरी नापिन्छ हेर्न नाम थिच्नुहोस्, सच्याउन पेन्सिल थिच्नुहोस्।");
  static String get edited => _t("Edited", "सच्याइएको");
  static String get editValue => _t("Edit", "सच्याउनुहोस्");
  static String get shareWithTailor => _t("Share with tailor", "दर्जीलाई पठाउनुहोस्");
  static String get progress => _t("Progress", "प्रगति");
  static String get shoeSize => _t("Shoe size", "जुत्ताको साइज");
  static String measureName(String key) => switch (key) {
        'height' => height,
        'chest' => chest,
        'waist' => waist,
        'hip' => hip,
        'shoulder' => shoulder,
        'sleeve' => sleeve,
        'inseam' => inseam,
        _ => key,
      };

  // Correct a value by hand (US-040)
  static String editMeasure(String label) => _t("Edit $label", "$label सच्याउनुहोस्");
  static String get enterANumber => _t("Enter a number.", "अंक लेख्नुहोस्।");
  static String valueRange(String low, String high) =>
      _t("Enter a value between $low and $high.", "$low देखि $high बीचको मान लेख्नुहोस्।");
  static String get measurementUpdated => _t("Measurement updated", "नाप अपडेट भयो");

  // How each measurement is taken (US-041)
  static String howToMeasure(String label) => _t("How to measure $label", "$label कसरी नाप्ने");

  // Share with a tailor (US-042)
  static String get tailorSheetTitle => _t("Share with your tailor", "दर्जीलाई नाप पठाउनुहोस्");
  static String get tailorSheetHelp => _t("Choose what to send. Only text is shared, never a photo.",
      "के पठाउने छान्नुहोस्। फोटो होइन, अक्षर मात्र जान्छ।");
  static String get tailorHeading => _t("Body measurements from NAAP", "नापबाट शरीरको नाप");
  static String get nameLabel => _t("Name", "नाम");
  static String get dateLabel => _t("Date", "मिति");
  static String get unitsLabel => _t("Units", "एकाइ");
  static String get share => _t("Share", "पठाउनुहोस्");
  static String get copyText => _t("Copy text", "कपी गर्नुहोस्");
  static String get copied => _t("Copied", "कपी भयो");
  static String get chooseAtLeastOne => _t("Choose at least one measurement.", "कम्तीमा एउटा नाप छान्नुहोस्।");

  // Family profiles (US-043)
  static String get familyProfiles => _t("Family profiles", "परिवारको प्रोफाइल");
  static String get familyHelp => _t(
      "Keep measurements for the people you shop for. Choose a person to see their sizes, or scan them to save their measurements under their name.",
      "तपाईंले किनमेल गरिदिने मान्छेको नाप राख्नुहोस्। साइज हेर्न मान्छे छान्नुहोस्, वा स्क्यान गरेर उनकै नाममा नाप सेभ गर्नुहोस्।");
  static String get addPerson => _t("Add person", "मान्छे थप्नुहोस्");
  static String get personAdded => _t("Person added", "मान्छे थपियो");
  static String get enterPersonName => _t("Enter their name.", "उनको नाम लेख्नुहोस्।");
  static String get relationship => _t("Relationship", "नाता");
  static String relationName(Relation r) => switch (r) {
        Relation.spouse => _t("Husband or wife", "श्रीमान् वा श्रीमती"),
        Relation.child => _t("Child", "छोराछोरी"),
        Relation.parent => _t("Parent", "आमाबुबा"),
        Relation.sibling => _t("Brother or sister", "दाजुभाइ वा दिदीबहिनी"),
        Relation.other => _t("Other", "अन्य"),
      };
  static String get familyHeightHelp => _t("Used as the scale when you scan them.", "स्क्यान गर्दा यही उचाइलाई आधार मानिन्छ।");
  static String get familyHeightRange =>
      _t("Height should be between 50 cm and 230 cm.", "उचाइ 50 cm देखि 230 cm बीच हुनुपर्छ।");
  static String get me => _t("Me", "म");
  static String get shoppingFor => _t("Shopping for", "कसका लागि किन्दै");
  static String nowShoppingFor(String name) => _t("Now shopping for $name", "अब $name का लागि किन्दै");
  static String get manageFamily => _t("Manage family profiles", "परिवारको प्रोफाइल मिलाउनुहोस्");
  static String get noFamilyYet => _t("No family members yet", "अहिलेसम्म परिवारको कोही छैन");
  static String get scanThisPerson => _t("Scan", "स्क्यान");
  static String get delete => _t("Delete", "मेटाउनुहोस्");
  static String deletePersonTitle(String name) => _t("Delete $name?", "$name लाई हटाउने?");
  static String get deletePersonBody => _t(
      "Their measurements, scans and avatar will be removed. This can't be undone.",
      "उनको नाप, स्क्यान र अवतार मेटिनेछ। यो फिर्ता हुँदैन।");
  static String get sizesHeading => _t("Sizes", "साइज");

  // Progress chart (US-044)
  static String get needSecondScan => _t(
      "You need a second scan to see a chart. Scan again in a few weeks to follow your progress.",
      "चार्ट हेर्न अर्को स्क्यान चाहिन्छ। प्रगति हेर्न केही हप्तापछि फेरि स्क्यान गर्नुहोस्।");
  static String changeSinceFirst(String change) => _t("Change since first scan: $change", "पहिलो स्क्यानदेखि फरक: $change");
  static String get tapAPoint => _t("Tap a point to see its date and value.", "मिति र मान हेर्न बिन्दु थिच्नुहोस्।");

  // Shoe size from A4 paper (US-045)
  static String get footHowTitle => _t("Measure your foot on A4 paper", "A4 कागजमा खुट्टा नाप्नुहोस्");
  static String get footStep1 => _t("Put a sheet of A4 paper on the floor with its short edge against a wall.",
      "A4 कागज भुइँमा राख्नुहोस्, छोटो किनारा भित्तामा टाँसेर।");
  static String get footStep2 => _t("Stand on it barefoot with your heel touching the wall.",
      "खाली खुट्टा कुर्कुच्चा भित्तामा टाँसेर कागजमाथि उभिनुहोस्।");
  static String get footStep3 => _t("Take the photo from straight above, with all four corners of the paper in view.",
      "कागजका चारै कुना देखिने गरी ठीक माथिबाट फोटो खिच्नुहोस्।");
  static String get chooseFromGallery => _t("Choose from gallery", "ग्यालेरीबाट छान्नुहोस्");
  static String tapCorners(int n) => _t("Tap corner $n of 4 of the paper", "कागजको कुना $n/4 थिच्नुहोस्");
  static String get tapHeel => _t("Tap the back of your heel", "कुर्कुच्चाको पछाडिको भाग थिच्नुहोस्");
  static String get tapToe => _t("Tap the tip of your longest toe", "सबैभन्दा लामो औंलाको टुप्पो थिच्नुहोस्");
  static String get paperNotInPhoto => _t(
      "The whole A4 sheet must be in the photo. Please retake it with some floor showing around the paper.",
      "पूरै A4 कागज फोटोमा हुनुपर्छ। कागज वरिपरि भुइँ देखिने गरी फेरि खिच्नुहोस्।");
  static String get paperCornersAgain => _t("Those points don't make a sheet of paper. Tap the four corners again.",
      "ती बिन्दुले कागजको आकार बनाएनन्। चारै कुना फेरि थिच्नुहोस्।");
  static String get footTapAgain => _t("That length doesn't look right. Tap the heel and toe again.",
      "यो लम्बाइ मिलेन। कुर्कुच्चा र औंला फेरि थिच्नुहोस्।");
  static String get undoTap => _t("Undo", "पछाडि फर्कनुहोस्");
  static String get retakePhoto => _t("Retake photo", "फोटो फेरि खिच्नुहोस्");
  static String get footLength => _t("Foot length", "खुट्टाको लम्बाइ");
  static String get cornersNotVisible => _t("I can't see all four corners", "चारै कुना देखिँदैनन्");
  static String get ukKids => _t("UK kids", "UK बालबालिका");
  static String get usKids => _t("US kids", "US बालबालिका");
  static String get usMen => _t("US men", "US पुरुष");
  static String get usWomen => _t("US women", "US महिला");
  static String get shoeSizeNote => _t("Sizes differ a little between brands, so check the brand's own chart as well.",
      "ब्रान्डअनुसार साइज अलिकति फरक हुन्छ, त्यसैले ब्रान्डको आफ्नै चार्ट पनि हेर्नुहोस्।");
  static String get measureAgain => _t("Measure again", "फेरि नाप्नुहोस्");

  // Shops and posts (Sprint 5: US-046, US-047)
  static String get sellOnNaap => _t("Sell on NAAP", "नापमा बेच्नुहोस्");
  static String get sellOnNaapHelp => _t("Open a shop and post your clothes", "पसल खोलेर आफ्ना लुगा पोस्ट गर्नुहोस्");
  static String get businessAccount => _t("Business account", "व्यापार खाता");
  static String get businessHelp => _t(
      "Tell us about your shop. The NAAP team checks your PAN number before your shop goes live.",
      "आफ्नो पसलको बारेमा बताउनुहोस्। पसल खुल्नुअघि नाप टिमले तपाईंको PAN नम्बर जाँच्छ।");
  static String get storeName => _t("Store name", "पसलको नाम");
  static String get panNumber => _t("PAN number", "PAN नम्बर");
  static String get shopPhone => _t("Phone number", "फोन नम्बर");
  static String get shopAddress => _t("Shop address", "पसलको ठेगाना");
  static String get enterStoreName => _t("Enter your store name.", "पसलको नाम लेख्नुहोस्।");
  static String get panNineDigits => _t("PAN number must be 9 digits.", "PAN नम्बर ९ अङ्कको हुनुपर्छ।");
  static String get phoneTenDigits =>
      _t("Enter a 10 digit mobile number starting with 97 or 98.", "९७ वा ९८ बाट सुरु हुने १० अङ्कको मोबाइल नम्बर लेख्नुहोस्।");
  static String get enterAddress => _t("Enter your shop address.", "पसलको ठेगाना लेख्नुहोस्।");
  static String get submit => _t("Submit", "पठाउनुहोस्");
  static String get requestSent => _t("Request sent. We'll check it soon.", "अनुरोध पठाइयो। हामी छिट्टै जाँच्छौं।");
  static String get waitingForApproval => _t("Waiting for approval", "स्वीकृतिको पर्खाइमा");
  static String get waitingHelp => _t(
      "The NAAP team is checking your shop. You can post clothes as soon as it is approved.",
      "नाप टिमले तपाईंको पसल जाँच्दैछ। स्वीकृत भएपछि लुगा पोस्ट गर्न सक्नुहुन्छ।");
  static String get checkAgain => _t("Check again", "फेरि जाँच्नुहोस्");
  static String get stillPending => _t("Still waiting. Please check again later.", "अझै पर्खाइमा। पछि फेरि जाँच्नुहोस्।");
  static String get shopRejected => _t("Your shop wasn't approved", "तपाईंको पसल स्वीकृत भएन");
  static String get shopRejectedHelp => _t(
      "Please check your PAN number and write to us from Help and feedback.",
      "आफ्नो PAN नम्बर जाँच्नुहोस् र मद्दत र प्रतिक्रियाबाट हामीलाई लेख्नुहोस्।");
  static String get myShop => _t("My shop", "मेरो पसल");
  static String get newPost => _t("New post", "नयाँ पोस्ट");
  static String get editPost => _t("Edit post", "पोस्ट बदल्नुहोस्");
  static String get itemName => _t("Item name", "सामानको नाम");
  static String get category => _t("Category", "किसिम");
  static String get categoryTop => _t("Top", "माथिको लुगा");
  static String get categoryJeans => _t("Jeans and trousers", "जिन्स र पाइन्ट");
  static String get categoryDress => _t("Dress", "पोसाक");
  static String get priceNpr => _t("Price (Rs)", "मूल्य (रु)");
  static String get sizesAvailable => _t("Sizes you have", "तपाईंसँग भएका साइज");
  static String get caption => _t("Caption", "विवरण");
  static String get photos => _t("Photos", "फोटोहरू");
  static String photosLimit(int max) => _t("Up to $max photos", "बढीमा $max वटा फोटो");
  static String get addPhotos => _t("Add photos", "फोटो थप्नुहोस्");
  static String get photoTooBig => _t("That photo is too big. Try another one.", "त्यो फोटो धेरै ठूलो छ। अर्को छान्नुहोस्।");
  static String get enterItemName => _t("Enter the item name.", "सामानको नाम लेख्नुहोस्।");
  static String get enterPrice => _t("Enter a price in rupees.", "रुपैयाँमा मूल्य लेख्नुहोस्।");
  static String get pickASize => _t("Pick at least one size.", "कम्तीमा एउटा साइज छान्नुहोस्।");
  static String get addAPhoto => _t("Add at least one photo.", "कम्तीमा एउटा फोटो थप्नुहोस्।");
  static String get saveDraft => _t("Save draft", "ड्राफ्ट सेभ गर्नुहोस्");
  static String get publish => _t("Publish", "प्रकाशित गर्नुहोस्");
  static String get draftSaved => _t("Draft saved. Shoppers can't see it yet.", "ड्राफ्ट सेभ भयो। ग्राहकले अझै देख्दैनन्।");
  static String get postPublished => _t("Published. Shoppers will see it in their feed.", "प्रकाशित भयो। ग्राहकले फिडमा देख्नेछन्।");

  // Sprint 5: shop profile, follow, feed, likes and comments, saved, product
  // page, share, report, badge, stock, garment scan and appearance
  static String get editShop => _t("Edit shop details", "पसलको विवरण बदल्नुहोस्");
  static String get shopBio => _t("About the shop", "पसलको बारेमा");
  static String followerCount(int n) => _t(n == 1 ? "1 follower" : "$n followers", "$n फलोअर");
  static String get myShopPage => _t("My shop page", "मेरो पसलको पेज");
  static String get drafts => _t("Drafts", "ड्राफ्टहरू");
  static String get untitled => _t("Untitled", "नाम नराखिएको");
  static String get more => _t("More", "थप");
  static String get noPostsYet => _t("No posts yet.", "अहिलेसम्म कुनै पोस्ट छैन।");
  static String get follow => _t("Follow", "फलो गर्नुहोस्");
  static String get following => _t("Following", "फलो गरिएका");
  static String get unfollow => _t("Unfollow", "अनफलो गर्नुहोस्");
  static String unfollowShop(String shop) => _t("Unfollow $shop?", "$shop लाई अनफलो गर्ने?");
  static String get notFollowingYet => _t(
      "You don't follow any shops yet. Tap Follow on a shop you like.",
      "तपाईंले अहिलेसम्म कुनै पसल फलो गर्नुभएको छैन। मन परेको पसलमा फलो थिच्नुहोस्।");
  static String get fromShops => _t("From the shops", "पसलहरूबाट");
  static String likeCount(int n) => _t(n == 1 ? "1 like" : "$n likes", "$n लाइक");
  static String get comments => _t("Comments", "प्रतिक्रियाहरू");
  static String get noCommentsYet => _t("No comments yet. Be the first.", "अहिलेसम्म कुनै प्रतिक्रिया छैन। पहिलो बन्नुहोस्।");
  static String get writeComment => _t("Write a comment", "प्रतिक्रिया लेख्नुहोस्");
  static String get deleteComment => _t("Delete your comment?", "आफ्नो प्रतिक्रिया मेटाउने?");
  static String get addedToSaved => _t("Added to Saved", "सेभमा थपियो");
  static String get removedFromSaved => _t("Removed from Saved", "सेभबाट हटाइयो");
  static String get removeFromSaved => _t("Remove from Saved", "सेभबाट हटाउनुहोस्");
  static String get nothingSaved => _t("Nothing saved yet", "अहिलेसम्म केही सेभ गरिएको छैन");
  static String get nothingSavedHelp => _t(
      "Tap the heart on any item to keep it here.", "कुनै पनि सामानको मुटु थिचेर यहाँ राख्नुहोस्।");
  static String get exploreClothes => _t("Explore clothes", "लुगा हेर्नुहोस्");
  static String get soldOut => _t("Sold out", "सकियो");
  static String get sizeChart => _t("Size chart", "साइज चार्ट");
  static String get fabric => _t("Fabric", "कपडा");
  static String get care => _t("Care", "हेरचाह");
  static String get tryOn => _t("Try on", "लगाएर हेर्नुहोस्");
  static String get addToBag => _t("Add to bag", "झोलामा थप्नुहोस्");
  static String get comingInLaterSprint => _t("This arrives in a later sprint.", "यो पछिको स्प्रिन्टमा आउँछ।");
  static String get postGone => _t("This post is no longer available.", "यो पोस्ट अब उपलब्ध छैन।");
  static String shareMessage(String shop, String item, int npr, String link) =>
      _t("$item from $shop, Rs $npr, on NAAP: $link", "नापमा $shop को $item, रु $npr: $link");
  static String get reportPost => _t("Report post", "पोस्ट रिपोर्ट गर्नुहोस्");
  static String get reportShop => _t("Report shop", "पसल रिपोर्ट गर्नुहोस्");
  static String get reasonFakeShop => _t("Fake shop", "नक्कली पसल");
  static String get reasonWrongItem => _t("Wrong item", "गलत सामान");
  static String get reasonOffensive => _t("Offensive", "आपत्तिजनक");
  static String get reasonOther => _t("Other", "अन्य");
  static String get reportThanks => _t("Thanks. The NAAP team will check it.", "धन्यवाद। नाप टिमले जाँच गर्नेछ।");
  static String get verifiedShop => _t("Verified shop", "प्रमाणित पसल");
  static String get verifiedExplain => _t(
      "The NAAP team has checked this shop's PAN or VAT registration and its contact details.",
      "नाप टिमले यो पसलको PAN वा VAT दर्ता र सम्पर्क विवरण जाँच गरेको छ।");
  static String get getVerified => _t("Get the verified badge", "प्रमाणित ब्याज लिनुहोस्");
  static String get badgeHelp => _t(
      "Send a clear photo of your PAN or VAT registration. The NAAP team checks it and adds the badge to your shop.",
      "आफ्नो PAN वा VAT दर्ताको स्पष्ट फोटो पठाउनुहोस्। नाप टिमले जाँचेर तपाईंको पसलमा ब्याज थप्छ।");
  static String get addRegistrationPhoto => _t("Add registration photo", "दर्ताको फोटो थप्नुहोस्");
  static String get photoAdded => _t("Photo added. Tap to change it", "फोटो थपियो। बदल्न थिच्नुहोस्");
  static String get sendRequest => _t("Send request", "अनुरोध पठाउनुहोस्");
  static String get badgeRequested => _t("Request sent. We'll check it soon.", "अनुरोध पठाइयो। हामी छिट्टै जाँच्छौं।");
  static String get stock => _t("Stock", "स्टक");
  static String get stockHelp =>
      _t("How many pieces are left in each size? 0 shows the size as sold out.", "हरेक साइजमा कति वटा बाँकी छन्? ० राख्दा त्यो साइज सकियो देखिन्छ।");
  static String get piecesLeft => _t("Pieces left", "बाँकी संख्या");
  static String get stockSaved => _t("Stock saved", "स्टक सेभ भयो");
  static String get lowStockTitle => _t("Running low", "थोरै बाँकी");
  static String lowStockLine(String item, String size, int left) =>
      _t("$item, size $size: $left left", "$item, साइज $size: $left वटा बाँकी");
  static String get scanGarment => _t("Scan garment", "लुगा स्क्यान गर्नुहोस्");
  static String get garmentHowTitle => _t("Measure the garment on the floor", "भुइँमा राखेर लुगा नाप्नुहोस्");
  static String get garmentStep1 => _t("Lay the garment flat on the floor, buttoned up, with no folds.",
      "लुगा बटन लगाएर, नखुम्च्याई भुइँमा फिँजाउनुहोस्।");
  static String get garmentStep2 => _t("Put a sheet of A4 paper on the floor right beside it.", "त्यसको छेउमा A4 कागज राख्नुहोस्।");
  static String get garmentStep3 => _t("Take the photo from straight above, with the whole garment and all four corners of the paper in view.",
      "पूरै लुगा र कागजका चारै कुना देखिने गरी ठीक माथिबाट फोटो खिच्नुहोस्।");
  static String garmentPartName(String part) {
    switch (part) {
      case 'chest':
        return _t("Chest width", "छातीको चौडाइ");
      case 'length':
        return _t("Length", "लम्बाइ");
      case 'sleeve':
        return _t("Sleeve", "बाहुला");
    }
    return part;
  }
  static String tapGarmentEnd(String part, int end) =>
      _t("$part: tap end $end of 2", "$part: छेउ $end/2 थिच्नुहोस्");
  static String get noSleeves => _t("No sleeves", "बाहुला छैन");
  static String get garmentTapAgain =>
      _t("That measurement doesn't look right. Tap both ends again.", "यो नाप मिलेन। दुवै छेउ फेरि थिच्नुहोस्।");
  static String get garmentMeasurements => _t("Garment measurements", "लुगाको नाप");
  static String get garmentCorrectHelp =>
      _t("Check each one and correct it if the scan is a little off.", "हरेक नाप जाँच्नुहोस् र अलिकति फरक भए सच्याउनुहोस्।");
  static String get garmentValueOff =>
      _t("One of the measurements is outside a sensible range.", "एउटा नाप मिल्ने दायराभन्दा बाहिर छ।");
  static String get appearance => _t("Appearance", "रूप");
  static String get appearanceLight => _t("Light", "उज्यालो");
  static String get appearanceDark => _t("Dark", "अँध्यारो");
  static String get appearanceAuto => _t("Auto", "स्वचालित");
  static String get appearanceAutoHelp => _t("Follows your phone's setting", "फोनको सेटिङ अनुसार");

  // Sprint 6: size advice (US-062 to US-068)
  static String get size => _t("Size", "साइज");
  static String get yourSizeShort => _t("(yours)", "(तपाईंको)");
  static String get scanToSeeYourSize => _t("Scan to see your size", "साइज हेर्न स्क्यान गर्नुहोस्");
  static String get yourSizeSoldOut => _t("Your size sold out", "तपाईंको साइज सकियो");
  static String get needMeasurementsForSize =>
      _t("Scan your body or enter your height to see your size for this item.",
          "यो सामानमा तपाईंको साइज हेर्न बडी स्क्यान गर्नुहोस् वा उचाइ लेख्नुहोस्।");
  static String get scanMyBody => _t("Scan my body", "मेरो बडी स्क्यान");
  static String get enterMyHeight => _t("Enter my height", "मेरो उचाइ लेख्नुहोस्");
  static String get basisScan => _t("Based on your body scan", "तपाईंको बडी स्क्यानमा आधारित");
  static String get basisTyped => _t("Based on measurements you entered", "तपाईंले लेखेको नापमा आधारित");
  static String get basisEstimate => _t("Estimated from your height", "तपाईंको उचाइबाट अनुमान गरिएको");
  static String betweenSizes(String tighter, String size) => _t(
      "You're between $tighter and $size. $tighter is the tighter one.",
      "तपाईं $tighter र $size को बीचमा हुनुहुन्छ। $tighter अलि कसिलो हुन्छ।");
  static String forYourFit(String fit) => _t("Chosen for your $fit fit", "तपाईंको $fit फिट अनुसार छानिएको");
  static String get oneCutOnly => _t("One cut only", "एउटै कट मात्र");
  static String get strongMatch => _t("Strong match", "धेरै मिल्छ");
  static String get goodMatch => _t("Good match", "राम्रो मिल्छ");
  static String get roughGuide => _t("Rough guide", "अन्दाजी मात्र");
  static String chartFrom(String date) => _t("Size chart from $date", "$date को साइज चार्ट");
  static String get howWeChose => _t("How we chose this size", "यो साइज कसरी छानियो");
  static String get measurementsUsed => _t("Measurements used", "प्रयोग गरिएको नाप");
  static String sizeMadeFor(String size, String value) => _t("$size is made for $value", "$size $value का लागि बनेको");
  static String get fitTight => _t("Tight", "कसिलो");
  static String get fitSnug => _t("Snug", "अलि कसिलो");
  static String get fitGood => _t("Good fit", "ठ्याक्कै मिल्छ");
  static String get fitLoose => _t("Loose", "खुकुलो");
  static String roomLeft(String cm) => _t("$cm cm of room", "$cm सेमी ठाउँ बाँकी");
  static String tooSmallBy(String cm) => _t("$cm cm too small", "$cm सेमी सानो");
  static String get standardChartNote =>
      _t("NAAP's standard chart. This shop hasn't uploaded its own yet.", "नापको सामान्य चार्ट। यो पसलले आफ्नो चार्ट अझै राखेको छैन।");
  static String get shopChartNote => _t("This shop's own size chart.", "यो पसलको आफ्नै साइज चार्ट।");
  static String get chartBodyNote =>
      _t("Numbers are the body measurement each size is made for.", "अंकहरू हरेक साइज बनेको शरीरको नाप हुन्।");

  // Sprint 6: size chart upload (US-065)
  static String get uploadSizeChart => _t("Upload size chart", "साइज चार्ट राख्नुहोस्");
  static String get uploadSizeChartHelp => _t(
      "Choose a CSV file with a Size column and chest, waist or hip in cm, or a photo of a printed chart. You can check and correct every value before saving.",
      "Size स्तम्भ र सेमीमा छाती, कम्मर वा हिप भएको CSV फाइल, वा छापिएको चार्टको फोटो छान्नुहोस्। सेभ गर्नुअघि हरेक अंक जाँचेर सच्याउन सक्नुहुन्छ।");
  static String garmentKind(String kind) {
    switch (kind) {
      case 'top':
        return _t("Tops", "माथिल्लो लुगा");
      case 'jeans':
        return _t("Jeans and trousers", "जिन्स र पाइन्ट");
      case 'dress':
        return _t("Dresses and kurtas", "ड्रेस र कुर्ता");
    }
    return kind;
  }
  static String get chooseCsvFile => _t("Choose a CSV file", "CSV फाइल छान्नुहोस्");
  static String get photoOfChart => _t("Photo of a printed chart", "छापिएको चार्टको फोटो");
  static String chartMissingColumns(String columns) =>
      _t("The chart is missing this column: $columns", "चार्टमा यो स्तम्भ छैन: $columns");
  static String get chartNothingRead =>
      _t("We couldn't read any sizes from that. Try another file or a clearer photo.",
          "त्यसबाट कुनै साइज पढ्न सकिएन। अर्को फाइल वा अझ प्रस्ट फोटो प्रयास गर्नुहोस्।");
  static String get checkChart => _t("Check the sizes", "साइजहरू जाँच्नुहोस्");
  static String get addSizeRow => _t("Add a size", "साइज थप्नुहोस्");
  static String get chartInCm => _t("All values in cm.", "सबै अंक सेमीमा।");
  static String get saveChart => _t("Save chart", "चार्ट सेभ गर्नुहोस्");
  static String chartNeedsRows(String column) =>
      _t("Add at least one size with its $column.", "कम्तीमा एउटा साइज र त्यसको $column थप्नुहोस्।");
  static String get chartSaved =>
      _t("Size chart saved. Shoppers' size advice now uses it.", "साइज चार्ट सेभ भयो। अब ग्राहकको साइज सल्लाह यसैबाट हुन्छ।");

  // Sprint 6: 3D avatar (US-069 to US-074)
  static String get myAvatar => _t("My avatar", "मेरो अवतार");
  static String get demoAvatar => _t("Demo avatar", "नमुना अवतार");
  static String get buildingAvatar => _t("Building your avatar...", "तपाईंको अवतार बन्दैछ...");
  static String get avatarNeedsMeasurements =>
      _t("Your avatar is built from your measurements. Scan your body first.",
          "तपाईंको अवतार तपाईंको नापबाट बन्छ। पहिले बडी स्क्यान गर्नुहोस्।");
  static String get createAvatar => _t("Create my avatar", "मेरो अवतार बनाउनुहोस्");
  static String get createAvatarHelp => _t(
      "Make a 3D avatar from your measurements to see how clothes sit on your body. It has no face and no photos.",
      "लुगा तपाईंको शरीरमा कस्तो बस्छ हेर्न नापबाट 3D अवतार बनाउनुहोस्। यसमा अनुहार र फोटो हुँदैन।");
  static String get avatarSemantics =>
      _t("Your 3D avatar. Drag left or right to turn it.", "तपाईंको 3D अवतार। घुमाउन दायाँ वा बायाँ तान्नुहोस्।");
  static String get dragToTurn => _t("Drag to turn. Double-tap to face forward.", "घुमाउन तान्नुहोस्। अगाडि फर्काउन दुई पटक थिच्नुहोस्।");
  static String get turnLeft => _t("Turn left", "बायाँ घुमाउनुहोस्");
  static String get turnRight => _t("Turn right", "दायाँ घुमाउनुहोस्");
  static String get faceForward => _t("Face forward", "अगाडि फर्काउनुहोस्");
  static String get showMeasurements => _t("Show measurements", "नाप देखाउनुहोस्");
  static String get avatarSettings => _t("Avatar settings", "अवतार सेटिङ");
  static String get noFaceNote => _t("Your avatar never shows a face from your photos, and no photo is saved with it.",
      "तपाईंको अवतारमा फोटोबाट अनुहार कहिल्यै देखिँदैन, र कुनै फोटो सेभ हुँदैन।");
  static String get skinTone => _t("Skin tone", "छालाको रङ");
  static String skinToneNumber(int n) => _t("Skin tone $n of 6", "छालाको रङ $n/6");
  static String get hairStyle => _t("Hair", "कपाल");
  static String get hairNone => _t("None", "छैन");
  static String get hairShort => _t("Short", "छोटो");
  static String get hairLong => _t("Long", "लामो");
  static String get hairBun => _t("Bun", "जुरो");
  static String get deleteAvatar => _t("Delete avatar", "अवतार मेटाउनुहोस्");
  static String get deleteAvatarTitle => _t("Delete your avatar?", "आफ्नो अवतार मेटाउने?");
  static String get deleteAvatarBody => _t(
      "It will be removed from this phone and from NAAP's server. Your measurements stay.",
      "यो फोन र नापको सर्भरबाट हटाइनेछ। तपाईंको नाप भने रहन्छ।");
  static String get avatarDeleted => _t("Avatar deleted", "अवतार मेटाइयो");
  static String get needAvatarTitle => _t("Create your avatar first", "पहिले आफ्नो अवतार बनाउनुहोस्");
  static String get needAvatarBody =>
      _t("Try-on shows clothes on your avatar, so you need one first.", "ट्राइ-अनले लुगा अवतारमा देखाउँछ, त्यसैले पहिले अवतार चाहिन्छ।");

  // Sprint 6: team review (US-075)
  static String get teamReview => _t("Team review", "टिम समीक्षा");
  static String get teamReviewHelp => _t("Shops, badges and reports", "पसल, ब्याज र रिपोर्ट");
  static String get reviewShops => _t("Shops", "पसल");
  static String get reviewBadges => _t("Badges", "ब्याज");
  static String get reviewReports => _t("Reports", "रिपोर्ट");
  static String get nothingToReview => _t("Nothing to review right now.", "अहिले समीक्षा गर्न केही छैन।");
  static String get approve => _t("Approve", "स्वीकृत");
  static String get reject => _t("Reject", "अस्वीकृत");
  static String get grant => _t("Grant", "दिनुहोस्");
  static String get refuse => _t("Refuse", "नदिनुहोस्");
  static String get remove => _t("Remove", "हटाउनुहोस्");
  static String get restore => _t("Restore", "फिर्ता देखाउनुहोस्");
  static String get markChecked => _t("Mark as checked", "जाँचियो भनी राख्नुहोस्");
  static String get openPost => _t("Open post", "पोस्ट खोल्नुहोस्");
  static String reportedShop(String name) => _t("Shop reported: $name", "रिपोर्ट गरिएको पसल: $name");
  static String reportCount(int n) => n == 1 ? _t("1 report", "१ रिपोर्ट") : _t("$n reports", "$n रिपोर्ट");
  static String reasonName(String reason) {
    switch (reason) {
      case 'fakeShop':
        return reasonFakeShop;
      case 'wrongItem':
        return reasonWrongItem;
      case 'offensive':
        return reasonOffensive;
    }
    return reasonOther;
  }
}
