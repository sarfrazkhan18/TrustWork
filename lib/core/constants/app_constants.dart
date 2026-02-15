import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF1A237E); // Trust Blue
  static const Color primaryLight = Color(0xFF534BAE);
  static const Color primaryDark = Color(0xFF000051);
  
  // Secondary Colors
  static const Color secondary = Color(0xFF009688); // Emerald Green
  static const Color secondaryLight = Color(0xFF52C7B8);
  static const Color secondaryDark = Color(0xFF00675B);
  
  // Accent Colors
  static const Color accent = Color(0xFFFF9800); // Orange
  static const Color accentLight = Color(0xFFFFC947);
  static const Color accentDark = Color(0xFFC66900);

  // Background Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color surfaceLight = Color(0xFFFAFAFA);
  static const Color card = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textLight = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFF44336);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFFE3F2FD);

  // Verification Badge Colors
  static const Color verified = Color(0xFF4CAF50);
  static const Color unverified = Color(0xFF9E9E9E);
  static const Color pending = Color(0xFFFF9800);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF1A237E),
    Color(0xFF3949AB),
  ];
  
  static const List<Color> secondaryGradient = [
    Color(0xFF009688),
    Color(0xFF4DB6AC),
  ];
  
  static const List<Color> accentGradient = [
    Color(0xFFFF9800),
    Color(0xFFFFB74D),
  ];

  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: AppColors.primaryGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondary = LinearGradient(
    colors: AppColors.secondaryGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accent = LinearGradient(
    colors: AppColors.accentGradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient background = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F5)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppShadows {
  static List<BoxShadow> get light => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get medium => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get dark => [
    BoxShadow(
      color: AppColors.shadowDark,
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.shadowLight,
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

class AppDimensions {
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;

  static const double avatarS = 32.0;
  static const double avatarM = 48.0;
  static const double avatarL = 80.0;
  static const double avatarXL = 120.0;
}

class AppStrings {
  // App Info
  static const String appName = 'TrustWork Pakistan';
  static const String appNameUrdu = 'ٹرسٹ ورک پاکستان';
  static const String tagline = 'Verified Workers, Safe Homes';
  static const String taglineUrdu = 'تصدیق شدہ ورکرز، محفوظ گھر';

  // Authentication
  static const String enterPhone = 'Enter your mobile number';
  static const String enterPhoneUrdu = 'اپنا موبائل نمبر درج کریں';
  static const String sendCode = 'Send Code';
  static const String sendCodeUrdu = 'کوڈ بھیجیں';
  static const String enterOtp = 'Enter verification code';
  static const String enterOtpUrdu = 'تصدیقی کوڈ درج کریں';
  static const String verify = 'Verify';
  static const String verifyUrdu = 'تصدیق کریں';
  static const String codeSent = 'Code sent to';
  static const String codeSentUrdu = 'کوڈ بھیجا گیا';
  static const String didntReceive = "Didn't receive code?";
  static const String didntReceiveUrdu = 'کوڈ نہیں ملا؟';
  static const String resendCode = 'Resend Code';
  static const String resendCodeUrdu = 'کوڈ دوبارہ بھیجیں';

  // Role Selection
  static const String howUseApp = 'How will you use TrustWork?';
  static const String howUseAppUrdu = 'آپ ٹرسٹ ورک کیسے استعمال کریں گے؟';
  static const String iWantToHire = 'I want to hire';
  static const String iWantToHireUrdu = 'مجھے کام کے لیے بندہ چاہیے';
  static const String iWantToHireDesc = 'Find verified workers for your home or business';
  static const String iWantToHireDescUrdu = 'اپنے گھر یا کاروبار کے لیے تصدیق شدہ ورکرز تلاش کریں';
  static const String iAmLookingForWork = 'I am looking for work';
  static const String iAmLookingForWorkUrdu = 'مجھے کام چاہیے';
  static const String iAmLookingForWorkDesc = 'Create your profile and find job opportunities';
  static const String iAmLookingForWorkDescUrdu = 'اپنی پروفائل بنائیں اور ملازمت کے مواقع تلاش کریں';

  // Navigation
  static const String home = 'Home';
  static const String homeUrdu = 'گھر';
  static const String search = 'Search';
  static const String searchUrdu = 'تلاش';
  static const String jobs = 'Jobs';
  static const String jobsUrdu = 'ملازمتیں';
  static const String profile = 'Profile';
  static const String profileUrdu = 'پروفائل';
  static const String settings = 'Settings';
  static const String settingsUrdu = 'ترتیبات';

  // Categories
  static const String houseMaid = 'House Maid';
  static const String houseMaidUrdu = 'گھریلو ملازمہ';
  static const String driver = 'Driver';
  static const String driverUrdu = 'ڈرائیور';
  static const String cook = 'Cook';
  static const String cookUrdu = 'کھانے والا';
  static const String electrician = 'Electrician';
  static const String electricianUrdu = 'الیکٹریشن';
  static const String plumber = 'Plumber';
  static const String plumberUrdu = 'پلمبر';
  static const String acTechnician = 'AC Technician';
  static const String acTechnicianUrdu = 'اے سی میکانک';
  static const String nanny = 'Nanny';
  static const String nannyUrdu = 'ناینی';
  static const String cleaner = 'Cleaner';
  static const String cleanerUrdu = 'کلینر';
  static const String mason = 'Mason';
  static const String masonUrdu = 'رجائی';
  static const String carpenter = 'Carpenter';
  static const String carpenterUrdu = 'بُنّائی';

  // Verification
  static const String cnicVerified = 'CNIC Verified';
  static const String cnicVerifiedUrdu = 'شناختی کارڈ کی تصدیق';
  static const String phoneVerified = 'Phone Verified';
  static const String phoneVerifiedUrdu = 'فون کی تصدیق';
  static const String policeCheckClear = 'Police Check Clear';
  static const String policeCheckClearUrdu = 'پولیس ریکارڈ صاف';
  static const String policeCheckPending = 'Police Check Pending';
  static const String policeCheckPendingUrdu = 'پولیس ریکارڈ زیر التواء';
  static const String verified = 'Verified';
  static const String verifiedUrdu = 'تصدیق شدہ';
  static const String unverified = 'Unverified';
  static const String unverifiedUrdu = 'غیر تصدیق شدہ';
  static const String trustScore = 'Trust Score';
  static const String trustScoreUrdu = 'اعتماد کا سکور';

  // Actions
  static const String continueBtn = 'Continue';
  static const String continueBtnUrdu = 'جاری رکھیں';
  static const String save = 'Save';
  static const String saveUrdu = 'محفوظ کریں';
  static const String submit = 'Submit';
  static const String submitUrdu = 'جمع کروائیں';
  static const String cancel = 'Cancel';
  static const String cancelUrdu = 'منسوخ کریں';
  static const String edit = 'Edit';
  static const String editUrdu = 'ترمیم کریں';
  static const String delete = 'Delete';
  static const String deleteUrdu = 'حذف کریں';
  static const String call = 'Call';
  static const String callUrdu = 'کال کریں';
  static const String chat = 'Chat';
  static const String chatUrdu = 'چیٹ کریں';
  static const String searchBtn = 'Search';
  static const String searchBtnUrdu = 'تلاش کریں';
  static const String filter = 'Filter';
  static const String filterUrdu = 'فلٹر';
  static const String apply = 'Apply';
  static const String applyUrdu = 'اپلائی کریں';
  static const String hire = 'Hire';
  static const String hireUrdu = 'رکھ لیں';
  static const String viewProfile = 'View Profile';
  static const String viewProfileUrdu = 'پروفائل دیکھیں';
  static const String saveProfile = 'Save Profile';
  static const String saveProfileUrdu = 'پروفائل محفوظ کریں';

  // Status
  static const String available = 'Available';
  static const String availableUrdu = 'دستیاب';
  static const String notAvailable = 'Not Available';
  static const String notAvailableUrdu = 'دستیاب نہیں';
  static const String pending = 'Pending';
  static const String pendingUrdu = 'زیر التواء';
  static const String approved = 'Approved';
  static const String approvedUrdu = 'منظور شدہ';
  static const String rejected = 'Rejected';
  static const String rejectedUrdu = 'مسترد شدہ';
  static const String loading = 'Loading...';
  static const String loadingUrdu = 'لوڈ ہو رہا ہے...';
  static const String error = 'Something went wrong';
  static const String errorUrdu = 'کچھ غلط ہو گیا';
  static const String noResults = 'No results found';
  static const String noResultsUrdu = 'کوئی نتیجہ نہیں ملا';

  // Profile Sections
  static const String about = 'About';
  static const String aboutUrdu = 'متعلق';
  static const String skills = 'Skills';
  static const String skillsUrdu = 'ہنر';
  static const String experience = 'Work Experience';
  static const String experienceUrdu = 'کام کا تجربہ';
  static const String availability = 'Availability';
  static const String availabilityUrdu = 'دستیابی';
  static const String rates = 'Rates';
  static const String ratesUrdu = 'اجرت';
  static const String reviews = 'Reviews';
  static const String reviewsUrdu = 'جائزے';
  static const String savedWorkers = 'Saved Workers';
  static const String savedWorkersUrdu = 'محفوظ کردہ ورکرز';
  static const String applications = 'Applications';
  static const String applicationsUrdu = 'درخواستیں';

  // Errors
  static const String phoneInvalid = 'Please enter a valid phone number';
  static const String phoneInvalidUrdu = 'درست فون نمبر درج کریں';
  static const String cnicInvalid = 'Please enter a valid CNIC number';
  static const String cnicInvalidUrdu = 'درست شناختی کارڈ نمبر درج کریں';
  static const String nameRequired = 'Name is required';
  static const String nameRequiredUrdu = 'نام ضروری ہے';
  static const String cityRequired = 'Please select a city';
  static const String cityRequiredUrdu = 'شہر کا انتخاب کریں';
  static const String skillRequired = 'Please select at least one skill';
  static const String skillRequiredUrdu = 'کم از کم ایک ہنر کا انتخاب کریں';
  static const String rateRequired = 'Please set your rate';
  static const String rateRequiredUrdu = 'اپنی اجرت طے کریں';
  static const String photoRequired = 'Please upload a profile photo';
  static const String photoRequiredUrdu = 'پروفائل فوٹو اپلوڈ کریں';
  static const String cnicRequired = 'Please upload CNIC images';
  static const String cnicRequiredUrdu = 'شناختی کارڈ کی تصویریں اپلوڈ کریں';

  // Safety Warnings
  static const String safetyWarning1 = 'Always verify CNIC in person before hiring.';
  static const String safetyWarning1Urdu = 'کام پر رکھنے سے پہلے ہمیشہ شناختی کارڈ ذاتی طور پر چیک کریں۔';
  static const String safetyWarning2 = 'Meet in a public place for first meeting.';
  static const String safetyWarning2Urdu = 'پہلی ملاقات عوامی جگہ پر کریں۔';
  static const String safetyWarning3 = 'TrustWork verifies identity only, not work quality.';
  static const String safetyWarning3Urdu = 'ٹرسٹ ورک صرف شناخت کی تصدیق کرتا ہے، کام کے معیار کی نہیں۔';
  static const String safetyWarning4 = 'Always read reviews before hiring.';
  static const String safetyWarning4Urdu = 'کام پر رکھنے سے پہلے ہمیشہ جائزے پڑھیں۔';

  // Placeholders
  static const String searchPlaceholder = 'Search for "Plumber", "Driver"...';
  static const String searchPlaceholderUrdu = 'پلمبر، ڈرائیور تلاش کریں...';
  static const String bioPlaceholder = 'Tell employers about yourself...';
  static const String bioPlaceholderUrdu = 'اپنے بارے میں بتائیں...';

  // Cities
  static const List<String> pakistaniCities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Sialkot',
    'Gujranwala',
    'Hyderabad',
    'Sukkur',
    'Larkana',
    'Bahawalpur',
    'Sargodha',
  ];

  static const List<String> pakistaniCitiesUrdu = [
    'کراچی',
    'لاہور',
    'اسلام آباد',
    'راولپنڈی',
    'فیصل آباد',
    'ملتان',
    'پشاور',
    'کوئٹہ',
    'سیالکوٹ',
    'گجرانوالہ',
    'حیدرآباد',
    'سکھر',
    'لاکھنا',
    'بہاولپور',
    'سرگودھا',
  ];
}
