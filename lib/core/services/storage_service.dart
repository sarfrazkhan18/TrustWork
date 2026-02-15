import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static const String _languageKey = 'app_language';
  static const String _onboardingKey = 'onboarding_complete';
  static const String _userIdKey = 'user_id';
  static const String _roleKey = 'user_role';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Language
  static String getLanguage() {
    return _prefs.getString(_languageKey) ?? 'en';
  }

  static Future<void> setLanguage(String language) async {
    await _prefs.setString(_languageKey, language);
  }

  // Onboarding
  static bool isOnboardingComplete() {
    return _prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> setOnboardingComplete(bool complete) async {
    await _prefs.setBool(_onboardingKey, complete);
  }

  // User ID
  static String? getUserId() {
    return _prefs.getString(_userIdKey);
  }

  static Future<void> setUserId(String id) async {
    await _prefs.setString(_userIdKey, id);
  }

  // Role
  static String getUserRole() {
    return _prefs.getString(_roleKey) ?? '';
  }

  static Future<void> setUserRole(String role) async {
    await _prefs.setString(_roleKey, role);
  }

  // Clear all
  static Future<void> clearAll() async {
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_roleKey);
  }
}
