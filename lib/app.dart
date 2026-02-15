import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';
import 'core/services/storage_service.dart';
import 'core/translations/app_translations.dart';
import 'features/auth/views/splash_screen.dart';

class TrustWorkApp extends StatelessWidget {
  const TrustWorkApp({super.key});

  Locale _getLocale() {
    final language = StorageService.getLanguage();
    if (language == 'ur') {
      return const Locale('ur', 'PK');
    }
    return const Locale('en', 'US');
  }

  @override
  Widget build(BuildContext context) {
    final authService = Get.put(AuthService());

    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,

      // Translations
      translations: AppTranslations(),
      locale: _getLocale(),
      fallbackLocale: const Locale('en', 'US'),

      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ur', 'PK'),
      ],

      // Home
      home: const SplashScreen(),

      // Default transitions
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}
