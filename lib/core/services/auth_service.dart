import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  final SupabaseClient _supabase = Supabase.instance.client;

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString userRole = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _checkCurrentUser();

    // Listen to auth changes
    _supabase.auth.onAuthStateChange.listen((event) {
      currentUser.value = event.session?.user;
      if (event.session?.user != null) {
        _loadUserRole();
      }
    });
  }

  void _checkCurrentUser() {
    final session = _supabase.auth.currentSession;
    if (session?.user != null) {
      currentUser.value = session!.user;
      _loadUserRole();
    }
  }

  Future<void> _loadUserRole() async {
    if (currentUser.value == null) return;

    try {
      final response = await _supabase
          .from('users')
          .select('role')
          .eq('id', currentUser.value!.id)
          .single();

      userRole.value = response['role'] ?? '';
    } catch (e) {
      // User might not have a role yet
    }
  }

  Future<bool> sendOTP(String phoneNumber) async {
    isLoading.value = true;
    error.value = '';

    try {
      // Format phone number to ensure +92 prefix
      String formattedPhone = phoneNumber;
      if (!phoneNumber.startsWith('+92')) {
        if (phoneNumber.startsWith('0')) {
          formattedPhone = '+92${phoneNumber.substring(1)}';
        } else {
          formattedPhone = '+$phoneNumber';
        }
      }

      await _supabase.auth.signInWithOtp(
        phone: formattedPhone,
        options: OtpOptions(
          channel: OtpChannel.sms,
        ),
      );

      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
      return false;
    }
  }

  Future<bool> verifyOTP(String phoneNumber, String code) async {
    isLoading.value = true;
    error.value = '';

    try {
      // Format phone number
      String formattedPhone = phoneNumber;
      if (!phoneNumber.startsWith('+92')) {
        if (phoneNumber.startsWith('0')) {
          formattedPhone = '+92${phoneNumber.substring(1)}';
        } else {
          formattedPhone = '+$phoneNumber';
        }
      }

      final response = await _supabase.auth.verifyOTP(
        phone: formattedPhone,
        token: code,
      );

      isLoading.value = false;

      if (response.session != null) {
        currentUser.value = response.user;
        return true;
      }

      error.value = 'Invalid verification code';
      return false;
    } catch (e) {
      isLoading.value = false;
      error.value = 'Invalid or expired verification code';
      return false;
    }
  }

  Future<bool> createUserProfile({
    required String role,
    String? fullName,
  }) async {
    if (currentUser.value == null) return false;

    isLoading.value = true;
    error.value = '';

    try {
      // Check if user exists
      final existing = await _supabase
          .from('users')
          .select('id')
          .eq('id', currentUser.value!.id)
          .maybeSingle();

      if (existing == null) {
        // Create new user record
        await _supabase.from('users').insert({
          'id': currentUser.value!.id,
          'phone_number': currentUser.value!.phone,
          'role': role,
          'full_name': fullName,
          'language_pref': StorageService.getLanguage(),
        });
      } else {
        // Update existing user
        await _supabase
            .from('users')
            .update({'role': role, 'full_name': fullName})
            .eq('id', currentUser.value!.id);
      }

      userRole.value = role;
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
      return false;
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    currentUser.value = null;
    userRole.value = '';
    StorageService.clearAll();
  }

  bool get isLoggedIn => currentUser.value != null;
  bool get isEmployer => userRole.value == 'employer';
  bool get isWorker => userRole.value == 'worker';
}

class LanguageService extends GetxService {
  final RxString currentLanguage = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    currentLanguage.value = StorageService.getLanguage();
  }

  void toggleLanguage() {
    if (currentLanguage.value == 'en') {
      currentLanguage.value = 'ur';
    } else {
      currentLanguage.value = 'en';
    }
    StorageService.setLanguage(currentLanguage.value);
    Get.updateLocale(Locale(currentLanguage.value, 'PK'));
  }

  void setLanguage(String language) {
    currentLanguage.value = language;
    StorageService.setLanguage(language);
    Get.updateLocale(Locale(language, language == 'ur' ? 'PK' : 'US'));
  }

  bool get isEnglish => currentLanguage.value == 'en';
  bool get isUrdu => currentLanguage.value == 'ur';
}
