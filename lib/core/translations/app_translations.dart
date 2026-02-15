import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': _enUS,
    'ur_PK': _urPK,
  };

  static const Map<String, String> _enUS = {
    // App
    'app_name': 'TrustWork Pakistan',
    'tagline': 'Verified Workers, Safe Homes',
    
    // General
    'continue': 'Continue',
    'back': 'Back',
    'save': 'Save',
    'submit': 'Submit',
    'cancel': 'Cancel',
    'edit': 'Edit',
    'delete': 'Delete',
    'call': 'Call',
    'chat': 'Chat',
    'search': 'Search',
    'filter': 'Filter',
    'apply': 'Apply',
    'hire': 'Hire',
    'loading': 'Loading...',
    'error': 'Something went wrong',
    'no_results': 'No results found',
    'retry': 'Retry',
    
    // Auth
    'enter_phone': 'Enter your mobile number',
    'send_code': 'Send Code',
    'enter_otp': 'Enter verification code',
    'verify': 'Verify',
    'code_sent': 'Code sent to',
    'resend_code': 'Resend Code',
    'didnt_receive': "Didn't receive code?",
    
    // Role Selection
    'role_title': 'How will you use TrustWork?',
    'role_employer': 'I want to hire',
    'role_employer_desc': 'Find verified workers for your home or business',
    'role_worker': 'I am looking for work',
    'role_worker_desc': 'Create your profile and find job opportunities',
    
    // Worker Categories
    'house_maid': 'House Maid',
    'driver': 'Driver',
    'cook': 'Cook',
    'electrician': 'Electrician',
    'plumber': 'Plumber',
    'ac_technician': 'AC Technician',
    'nanny': 'Nanny',
    'cleaner': 'Cleaner',
    'mason': 'Mason',
    'carpenter': 'Carpenter',
    'all': 'All',
    
    // Verification
    'cnic_verified': 'CNIC Verified',
    'phone_verified': 'Phone Verified',
    'police_check_clear': 'Police Check Clear',
    'police_check_pending': 'Police Check Pending',
    'verified': 'Verified',
    'unverified': 'Unverified',
    'trust_score': 'Trust Score',
    
    // Profile
    'about': 'About',
    'skills': 'Skills',
    'experience': 'Work Experience',
    'availability': 'Availability',
    'rates': 'Rates',
    'reviews': 'Reviews',
    'saved_workers': 'Saved Workers',
    'applications': 'Applications',
    'settings': 'Settings',
    
    // Status
    'available': 'Available',
    'not_available': 'Not Available',
    'pending': 'Pending',
    'approved': 'Approved',
    'rejected': 'Rejected',
    
    // Profile Setup
    'full_name': 'Full Name',
    'date_of_birth': 'Date of Birth',
    'gender': 'Gender',
    'male': 'Male',
    'female': 'Female',
    'other': 'Other',
    'cnic_number': 'CNIC Number',
    'city': 'City',
    'area': 'Area/Neighborhood',
    'full_address': 'Full Address',
    'daily_rate': 'Daily Rate',
    'monthly_rate': 'Monthly Rate',
    'bio': 'Bio',
    'work_experience': 'Work Experience',
    'years': 'years',
    
    // Actions
    'contact': 'Contact',
    'call_now': 'Call Now',
    'whatsapp': 'WhatsApp',
    'save_to_list': 'Save to List',
    'remove_from_list': 'Remove from List',
    'view_profile': 'View Profile',
    'post_job': 'Post a Job',
    
    // Notifications
    'notifications': 'Notifications',
    'no_notifications': 'No notifications yet',
    
    // Messages
    'messages': 'Messages',
    'type_message': 'Type a message...',
    'send': 'Send',
    
    // Settings
    'language': 'Language',
    'english': 'English',
    'urdu': 'اردو',
    'push_notifications': 'Push Notifications',
    'email_notifications': 'Email Notifications',
    'sms_notifications': 'SMS Notifications',
    'privacy_policy': 'Privacy Policy',
    'terms_of_service': 'Terms of Service',
    'data_storage': 'Data & Storage',
    'help_faq': 'Help & FAQ',
    'contact_support': 'Contact Support',
    'report_problem': 'Report a Problem',
    'app_version': 'App Version',
    'rate_app': 'Rate the App',
    'logout': 'Logout',
    
    // Job
    'job_title': 'Job Title',
    'job_description': 'Job Description',
    'job_type': 'Job Type',
    'full_time': 'Full Time',
    'part_time': 'Part Time',
    'contract': 'Contract',
    'daily_wage': 'Daily Wage',
    'job_details': 'Job Details',
    'post_job': 'Post Job',
    'my_jobs': 'My Jobs',
    'no_jobs_posted': 'No jobs posted yet',
    
    // Application
    'application_received': 'Application Received',
    'application_accepted': 'Application Accepted',
    'application_rejected': 'Application Rejected',
    'view_applications': 'View Applications',
    'no_applications': 'No applications yet',
    
    // Reviews
    'write_review': 'Write a Review',
    'submit_review': 'Submit Review',
    'no_reviews': 'No reviews yet',
    'be_first_review': 'Be the first to review',
    
    // Errors
    'error_phone': 'Please enter a valid phone number',
    'error_name': 'Name is required',
    'error_city': 'Please select a city',
    'error_skill': 'Please select at least one skill',
    'error_rate': 'Please set your rate',
    'error_photo': 'Please upload a profile photo',
  };

  static const Map<String, String> _urPK = {
    // App
    'app_name': 'ٹرسٹ ورک پاکستان',
    'tagline': 'تصدیق شدہ ورکرز، محفوظ گھر',
    
    // General
    'continue': 'جاری رکھیں',
    'back': 'واپس',
    'save': 'محفوظ کریں',
    'submit': 'جمع کروائیں',
    'cancel': 'منسوخ کریں',
    'edit': 'ترمیم کریں',
    'delete': 'حذف کریں',
    'call': 'کال کریں',
    'chat': 'چیٹ کریں',
    'search': 'تلاش کریں',
    'filter': 'فلٹر',
    'apply': 'اپلائی کریں',
    'hire': 'رکھ لیں',
    'loading': 'لوڈ ہو رہا ہے...',
    'error': 'کچھ غلط ہو گیا',
    'no_results': 'کوئی نتیجہ نہیں ملا',
    'retry': 'دوبارہ کوشش کریں',
    
    // Auth
    'enter_phone': 'اپنا موبائل نمبر درج کریں',
    'send_code': 'کوڈ بھیجیں',
    'enter_otp': 'تصدیقی کوڈ درج کریں',
    'verify': 'تصدیق کریں',
    'code_sent': 'کوڈ بھیجا گیا',
    'resend_code': 'کوڈ دوبارہ بھیجیں',
    'didnt_receive': 'کوڈ نہیں ملا؟',
    
    // Role Selection
    'role_title': 'آپ ٹرسٹ ورک کیسے استعمال کریں گے؟',
    'role_employer': 'مجھے کام کے لیے بندہ چاہیے',
    'role_employer_desc': 'اپنے گھر یا کاروبار کے لیے تصدیق شدہ ورکرز تلاش کریں',
    'role_worker': 'مجھے کام چاہیے',
    'role_worker_desc': 'اپنی پروفائل بنائیں اور ملازمت کے مواقع تلاش کریں',
    
    // Worker Categories
    'house_maid': 'گھریلو ملازمہ',
    'driver': 'ڈرائیور',
    'cook': 'کھانے والا',
    'electrician': 'الیکٹریشن',
    'plumber': 'پلمبر',
    'ac_technician': 'اے سی میکانک',
    'nanny': 'ناینی',
    'cleaner': 'کلینر',
    'mason': 'رجائی',
    'carpenter': 'بُنّائی',
    'all': 'سب',
    
    // Verification
    'cnic_verified': 'شناختی کارڈ کی تصدیق',
    'phone_verified': 'فون کی تصدیق',
    'police_check_clear': 'پولیس ریکارڈ صاف',
    'police_check_pending': 'پولیس ریکارڈ زیر التواء',
    'verified': 'تصدیق شدہ',
    'unverified': 'غیر تصدیق شدہ',
    'trust_score': 'اعتماد کا سکور',
    
    // Profile
    'about': 'متعلق',
    'skills': 'ہنر',
    'experience': 'کام کا تجربہ',
    'availability': 'دستیابی',
    'rates': 'اجرت',
    'reviews': 'جائزے',
    'saved_workers': 'محفوظ کردہ ورکرز',
    'applications': 'درخواستیں',
    'settings': 'ترتیبات',
    
    // Status
    'available': 'دستیاب',
    'not_available': 'دستیاب نہیں',
    'pending': 'زیر التواء',
    'approved': 'منظور شدہ',
    'rejected': 'مسترد شدہ',
    
    // Profile Setup
    'full_name': 'پورا نام',
    'date_of_birth': 'تاریخ پیدائش',
    'gender': 'جنس',
    'male': 'مرد',
    'female': 'عورت',
    'other': 'دیگر',
    'cnic_number': 'شناختی کارڈ نمبر',
    'city': 'شہر',
    'area': 'علاقہ',
    'full_address': 'پتہ',
    'daily_rate': 'یومیہ اجرت',
    'monthly_rate': 'ماہانہ اجرت',
    'bio': 'مختصر تعارف',
    'work_experience': 'کام کا تجربہ',
    'years': 'سال',
    
    // Actions
    'contact': 'رابطہ کریں',
    'call_now': 'اب کال کریں',
    'whatsapp': 'واٹس ایپ',
    'save_to_list': 'فہرست میں محفوظ کریں',
    'remove_from_list': 'فہرست سے ہٹائیں',
    'view_profile': 'پروفائل دیکھیں',
    'post_job': 'ملازمت پوسٹ کریں',
    
    // Notifications
    'notifications': 'اطلاعات',
    'no_notifications': 'کوئی اطلاعات نہیں',
    
    // Messages
    'messages': 'پیغامات',
    'type_message': 'پیغام لکھیں...',
    'send': 'بھیجیں',
    
    // Settings
    'language': 'زبان',
    'english': 'English',
    'urdu': 'اردو',
    'push_notifications': 'پش نوٹیفیکیشن',
    'email_notifications': 'ای میل اطلاعات',
    'sms_notifications': 'ایس ایم ایس اطلاعات',
    'privacy_policy': 'پرائیویسی پالیسی',
    'terms_of_service': 'سروس کی شرائط',
    'data_storage': 'ڈیٹا اور اسٹوریج',
    'help_faq': 'مدد اور FAQ',
    'contact_support': 'سپورٹ سے رابطہ کریں',
    'report_problem': 'رپورٹ کریں',
    'app_version': 'ایپ ورژن',
    'rate_app': 'ایپ کو ریٹ کریں',
    'logout': 'لاگ آؤٹ',
    
    // Job
    'job_title': 'ملازمت کا عنوان',
    'job_description': 'ملازمت کی تفصیل',
    'job_type': 'ملازمت کی قسم',
    'full_time': 'پورے وقت',
    'part_time': 'پارٹ ٹائم',
    'contract': 'ٹرم',
    'daily_wage': 'روزانہ مزدوری',
    'job_details': 'ملازمت کی تفصیل',
    'post_job': 'ملازمت پوسٹ کریں',
    'my_jobs': 'میری ملازمتیں',
    'no_jobs_posted': 'کوئی ملازمت پوسٹ نہیں کی',
    
    // Application
    'application_received': 'درخواست موصول',
    'application_accepted': 'درخواست منظور',
    'application_rejected': 'درخواست مسترد',
    'view_applications': 'درخواستیں دیکھیں',
    'no_applications': 'کوئی درخواست نہیں',
    
    // Reviews
    'write_review': 'جائزہ لکھیں',
    'submit_review': 'جائزہ جمع کروائیں',
    'no_reviews': 'کوئی جائزہ نہیں',
    'be_first_review': 'پہلے جائزہ لکھنے والے بنیں',
    
    // Errors
    'error_phone': 'درست فون نمبر درج کریں',
    'error_name': 'نام ضروری ہے',
    'error_city': 'شہر کا انتخاب کریں',
    'error_skill': 'کم از کم ایک ہنر کا انتخاب کریں',
    'error_rate': 'اپنی اجرت طے کریں',
    'error_photo': 'پروفائل فوٹو اپلوڈ کریں',
  };
}
