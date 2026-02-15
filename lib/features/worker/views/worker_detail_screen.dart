import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/user_models.dart';
import '../../reviews/views/reviews_screen.dart';
import '../../employer/views/saved_workers_screen.dart';

class WorkerDetailScreen extends StatelessWidget {
  final WorkerProfile workerProfile;

  const WorkerDetailScreen({
    super.key,
    required this.workerProfile,
  });

  Future<void> _callWorker(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _whatsapp(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'https',
      path: 'wa.me/$phoneNumber',
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(        slivers: [
          // App Bar with Profile Header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary,
                      AppColors.primary,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Profile Photo
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: Text(
                              workerProfile.fullName
                                      ?.substring(0, 1)
                                      .toUpperCase() ??
                                  'W',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          if (workerProfile.isAvailable)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Name
                      Text(
                        workerProfile.fullName ?? 'Worker',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Skills
                      Wrap(
                        spacing: 8,
                        children: workerProfile.skills
                            .map((skill) => Chip(
                                  label: Text(
                                    skill,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  labelStyle: const TextStyle(color: Colors.white),
                                  side: BorderSide.none,
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      // Trusted Badge Display
                      if (workerProfile.hasTrustedBadge)
                        _buildTrustedBadge(workerProfile.trustedBadge),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Verification Badges
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Verification Status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _VerificationBadge(
                                  icon: Icons.badge,
                                  label: 'CNIC',
                                  isVerified: workerProfile.isCnicVerified,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _VerificationBadge(
                                  icon: Icons.phone,
                                  label: 'Phone',
                                  isVerified: workerProfile.isPhoneVerified,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _VerificationBadge(
                                  icon: Icons.local_police,
                                  label: 'Police',
                                  isVerified: workerProfile.isPoliceCleared,
                                  isPending:
                                      workerProfile.policeCheckStatus ==
                                          'pending',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Trust Score
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Trust Score',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTrustScoreColor(workerProfile.trustScore)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.verified_user,
                                      size: 16,
                                      color: _getTrustScoreColor(
                                          workerProfile.trustScore),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${workerProfile.trustScore}/100',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _getTrustScoreColor(
                                            workerProfile.trustScore),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Location
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.location_on, color: AppColors.primary),
                      title: Text(workerProfile.city),
                      subtitle: Text(workerProfile.area ?? 'Area not specified'),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rates
                  if (workerProfile.dailyRate != null ||
                      workerProfile.monthlyRate != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.paddingM),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Expected Rate',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (workerProfile.dailyRate != null)
                                  Expanded(
                                    child: _RateCard(
                                      label: 'Daily',
                                      rate: workerProfile.dailyRate!,
                                    ),
                                  ),
                                if (workerProfile.dailyRate != null &&
                                    workerProfile.monthlyRate != null)
                                  const SizedBox(width: 12),
                                if (workerProfile.monthlyRate != null)
                                  Expanded(
                                    child: _RateCard(
                                      label: 'Monthly',
                                      rate: workerProfile.monthlyRate!,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Reviews
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Reviews',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: AppColors.warning,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    workerProfile.averageRating
                                        .toStringAsFixed(1),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    ' (${workerProfile.totalReviews} reviews)',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () {
                                      Get.to(() => ReviewsScreen(
                                        workerId: workerProfile.userId,
                                        workerName: workerProfile.userId,
                                      ));
                                    },
                                    child: const Text('View All'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Sample Reviews
                          _ReviewItem(
                            name: 'Ali Khan',
                            rating: 5,
                            comment:
                                'Very reliable and professional. Highly recommended!',
                            date: '2 weeks ago',
                          ),
                          const Divider(),
                          _ReviewItem(
                            name: 'Sara Ahmed',
                            rating: 5,
                            comment:
                                'Great experience. Worker was punctual and skilled.',
                            date: '1 month ago',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Safety Warning
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.paddingM),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppStrings.safetyWarning1,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100), // Space for bottom buttons
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Action Buttons
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Save to List
              IconButton(
                onPressed: () async {
                  try {
                    final userId = FirebaseAuth.instance.currentUser?.uid;
                    if (userId != null) {
                      await SavedWorkersService.saveWorker(
                        employerId: userId,
                        workerId: workerProfile.userId,
                      );
                      Get.snackbar(
                        'Saved',
                        'Worker added to your saved list',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,
                      );
                    }
                  } catch (e) {
                    Get.snackbar(
                      'Error',
                      'Failed to save worker',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.error,
                      colorText: Colors.white,
                    );
                  }
                },
                icon: const Icon(Icons.favorite_border),
                color: AppColors.error,
                tooltip: 'Save to List',
              ),
              // WhatsApp
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _whatsapp('+923001234567'),
                  icon: const Icon(Icons.chat),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                  ),
                  label: const Text('WhatsApp'),
                ),
              ),
              const SizedBox(width: 12),
              // Call
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _callWorker('+923001234567'),
                  icon: const Icon(Icons.call),
                  label: const Text('Call Now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTrustScoreColor(int score) {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.warning;
    return AppColors.error;
  }
}

  Widget _buildTrustedBadge(String badge) {
    Color color;
    IconData icon;
    String label;

    switch (badge) {
      case 'premium':
        color = AppColors.accent;
        icon = Icons.workspace_premium;
        label = 'Premium Worker';
        break;
      case 'trusted':
        color = AppColors.success;
        icon = Icons.verified;
        label = 'Trusted Worker';
        break;
      case 'verified':
        color = AppColors.info;
        icon = Icons.verified_outlined;
        label = 'Verified Worker';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

class _VerificationBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isVerified;
  final bool isPending;

  const _VerificationBadge({
    required this.icon,
    required this.label,
    required this.isVerified,
    this.isPending = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.success.withOpacity(0.1)
            : isPending
                ? AppColors.pending.withOpacity(0.1)
                : AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            isVerified
                ? Icons.check_circle
                : isPending
                    ? Icons.pending
                    : Icons.cancel,
            color: isVerified
                ? AppColors.success
                : isPending
                    ? AppColors.pending
                    : AppColors.error,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isVerified
                  ? AppColors.success
                  : isPending
                      ? AppColors.pending
                      : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  final String label;
  final int rate;

  const _RateCard({
    required this.label,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'PKR ${rate.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String name;
  final int rating;
  final String comment;
  final String date;

  const _ReviewItem({
    required this.name,
    required this.rating,
    required this.comment,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Text(
                name.substring(0, 1),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  size: 14,
                  color: AppColors.warning,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          comment,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
