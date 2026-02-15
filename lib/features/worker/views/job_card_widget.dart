import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/job_model.dart';

class JobCardWidget extends StatelessWidget {
  final JobModel job;
  final VoidCallback onTap;

  const JobCardWidget({
    super.key,
    required this.job,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Company Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.surface,
                    backgroundImage: job.employerProfileImage != null
                        ? NetworkImage(job.employerProfileImage!)
                        : null,
                    child: job.employerProfileImage == null
                        ? const Icon(Icons.business, color: AppColors.primary)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  // Title and Company
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.employerName,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Urgent Badge
                  if (job.isUrgent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.flash_on, size: 14, color: AppColors.error),
                          SizedBox(width: 2),
                          Text(
                            'Urgent',
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: AppDimensions.paddingM),

              // Badge Requirement
              if (job.trustedBadgeRequired != TrustedBadgeRequirement.none)
                _buildBadgeChip(),

              // Skills
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: job.requiredSkills.take(3).map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      skill,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppDimensions.paddingM),

              // Info Row
              Row(
                children: [
                  // Location
                  Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    job.city,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Salary
                  if (job.salaryMin != null || job.salaryMax != null) ...[
                    Icon(Icons.attach_money, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      _formatSalary(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: AppDimensions.paddingS),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Time ago
                  Text(
                    _getTimeAgo(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  // Applicants count
                  Row(
                    children: [
                      Icon(Icons.people_outline, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${job.applicantsCount} applicants',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeChip() {
    Color color;
    IconData icon;
    String text;

    switch (job.trustedBadgeRequired) {
      case TrustedBadgeRequirement.verified:
        color = AppColors.info;
        icon = Icons.verified_outlined;
        text = 'Verified';
        break;
      case TrustedBadgeRequirement.trusted:
        color = AppColors.success;
        icon = Icons.verified;
        text = 'Trusted';
        break;
      case TrustedBadgeRequirement.premium:
        color = AppColors.accent;
        icon = Icons.workspace_premium;
        text = 'Premium';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$text Required',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSalary() {
    final formatter = NumberFormat.compact();
    if (job.salaryMin != null && job.salaryMax != null) {
      return '${formatter.format(job.salaryMin)} - ${formatter.format(job.salaryMax)}/mo';
    } else if (job.salaryMin != null) {
      return '${formatter.format(job.salaryMin)}+/mo';
    } else if (job.salaryMax != null) {
      return 'Up to ${formatter.format(job.salaryMax)}/mo';
    }
    return '';
  }

  String _getTimeAgo() {
    final now = DateTime.now();
    final diff = now.difference(job.createdAt);

    if (diff.inDays > 30) {
      return DateFormat('MMM dd').format(job.createdAt);
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
