import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../employer/views/employer_home_screen.dart';
import '../../worker/views/worker_home_screen.dart';
import '../../worker/views/worker_profile_setup_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Header
              const Icon(
                Icons.verified_user_rounded,
                size: 60,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),

              const Text(
                'How will you use\nTrustWork?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              const Text(
                'Choose your role to get started',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 48),

              // Role Cards
              Expanded(
                child: Column(
                  children: [
                    // Employer Card
                    _RoleCard(
                      icon: Icons.home_work_rounded,
                      title: 'I want to hire',
                      titleUrdu: 'مجھے کام کے لیے بندہ چاہیے',
                      description: 'Find verified workers for your home or business',
                      descriptionUrdu: 'اپنے گھر یا کاروبار کے لیے تصدیق شدہ ورکرز تلاش کریں',
                      color: AppColors.primary,
                      onTap: () async {
                        await authService.createUserProfile(role: 'employer');
                        Get.offAll(() => const EmployerHomeScreen());
                      },
                    ),

                    const SizedBox(height: 16),

                    // Worker Card
                    _RoleCard(
                      icon: Icons.badge_rounded,
                      title: 'I am looking for work',
                      titleUrdu: 'مجھے کام چاہیے',
                      description: 'Create your profile and find job opportunities',
                      descriptionUrdu: 'اپنی پروفائل بنائیں اور ملازمت کے مواقع تلاش کریں',
                      color: AppColors.secondary,
                      onTap: () async {
                        await authService.createUserProfile(role: 'worker');
                        Get.offAll(() => const WorkerProfileSetupScreen());
                      },
                    ),
                  ],
                ),
              ),

              // Language Toggle
              TextButton.icon(
                onPressed: () {
                  // Toggle language
                },
                icon: const Icon(Icons.language, size: 20),
                label: const Text('English / اردو'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionUrdu;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionUrdu,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    titleUrdu,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
