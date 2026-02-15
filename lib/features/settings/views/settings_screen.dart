import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../auth/views/phone_auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentLanguage = 'en';
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _currentLanguage = StorageService.getLanguage();
      // Load other settings from SharedPreferences or Firebase
    });
  }

  Future<void> _changeLanguage(String language) async {
    setState(() => _isLoading = true);
    
    await StorageService.setLanguage(language);
    setState(() {
      _currentLanguage = language;
      _isLoading = false;
    });

    // Update app locale
    Get.updateLocale(Locale(language));

  Future<void> _toggleNotifications(bool value) async {
    setState(() {
      _notificationsEnabled = value;
    });
    // Save to SharedPreferences or Firebase
  }

  Future<void> _toggleEmailNotifications(bool value) async {
    setState(() {
      _emailNotifications = value;
    });
  }

  Future<void> _toggleSmsNotifications(bool value) async {
    setState(() {
      _smsNotifications = value;
    });
  }

  Future<void> _logout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(
          _currentLanguage == 'en' ? 'Logout' : 'لاگ آؤٹ',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          _currentLanguage == 'en' 
              ? 'Are you sure you want to logout?' 
              : 'کیا آپ واقعی لاگ آؤٹ کرنا چاہتے ہیں؟',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              _currentLanguage == 'en' ? 'Cancel' : 'منسوخ کریں',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(
              _currentLanguage == 'en' ? 'Logout' : 'لاگ',
            ),
          آؤٹ ),
        ],
      ),
    );

    if (confirmed == true) {
      final authService = Get.find<AuthService>();
      await authService.signOut();
      Get.offAll(() => const PhoneAuthScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('settings'.tr),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              children: [
                // Language Section
                _buildSectionTitle('language'.tr),
                _buildLanguageCard(),
                const SizedBox(height: AppDimensions.paddingL),

                // Notifications Section
                _buildSectionTitle('notifications'.tr),
                _buildNotificationsCard(),
                const SizedBox(height: AppDimensions.paddingL),

                // Privacy & Security Section
                _buildSectionTitle('Privacy & Security'),
                _buildPrivacyCard(),
                const SizedBox(height: AppDimensions.paddingL),

                // Support Section
                _buildSectionTitle('Support'),
                _buildSupportCard(),
                const SizedBox(height: AppDimensions.paddingL),

                // About Section
                _buildSectionTitle('About'),
                _buildAboutCard(),
                const SizedBox(height: AppDimensions.paddingL),

                // Logout Button
                _buildLogoutButton(),
                const SizedBox(height: AppDimensions.paddingXL),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppDimensions.paddingS,
        left: AppDimensions.paddingXS,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildLanguageCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildLanguageOption(
            'English',
            'en',
            _currentLanguage == 'en',
          ),
          const Divider(height: 1),
          _buildLanguageOption(
            'اردو (Urdu)',
            'ur',
            _currentLanguage == 'ur',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String title, String code, bool isSelected) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppColors.primary)
          : const Icon(Icons.circle_outlined, color: AppColors.textSecondary),
      onTap: () => _changeLanguage(code),
    );
  }

  Widget _buildNotificationsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: Text(
              _currentLanguage == 'en' ? 'Push Notifications' : 'پش نوٹیفیکیشن',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              _currentLanguage == 'en'
                  ? 'Receive notifications on your device'
                  : 'اپنے آلات پر اطلاعات حاصل کریں',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            value: _notificationsEnabled,
            activeColor: AppColors.primary,
            onChanged: _toggleNotifications,
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(
              _currentLanguage == 'en' ? 'Email Notifications' : 'ای میل اطلاعات',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            value: _emailNotifications,
            activeColor: AppColors.primary,
            onChanged: _toggleEmailNotifications,
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: Text(
              _currentLanguage == 'en' ? 'SMS Notifications' : 'ایس ایم ایس اطلاعات',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            value: _smsNotifications,
            activeColor: AppColors.primary,
            onChanged: _toggleSmsNotifications,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Privacy Policy' : 'پرائیویسی پالیسی',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open privacy policy
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.description_outlined, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Terms of Service' : 'سروس کی شرائط',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open terms of service
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.shield_outlined, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Data & Storage' : 'ڈیٹا اور اسٹوریج',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open data & storage settings
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.help_outline, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Help & FAQ' : 'مدد اور FAQ',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open help & FAQ
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.chat_outlined, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Contact Support' : 'سپورٹ سے رابطہ کریں',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open contact support
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Report a Problem' : 'رپورٹ کریں',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open report problem
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius(AppDimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'App Version' : 'ایپ ورژن',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Text(
              '1.0.0',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.star_outline, color: AppColors.primary),
            title: Text(
              _currentLanguage == 'en' ? 'Rate the App' : 'ایپ کو ریٹ کریں',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: () {
              // Open app store rating
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: OutlinedButton.icon(
        onPressed: _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
        ),
        icon: const Icon(Icons.logout),
        label: Text(
          _currentLanguage == 'en' ? 'Logout' : 'لاگ آؤٹ',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
