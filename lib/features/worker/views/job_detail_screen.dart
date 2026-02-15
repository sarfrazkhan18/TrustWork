import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/job_service.dart';
import '../../../models/job_model.dart';
import '../../../models/user_models.dart';
import '../../../core/services/auth_service.dart';

class JobDetailScreen extends StatefulWidget {
  final JobModel job;
  
  const JobDetailScreen({super.key, required this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _isApplying = false;
  bool _hasApplied = false;
  bool _meetsRequirements = false;
  
  final _coverLetterController = TextEditingController();
  final _salaryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkApplicationStatus();
    _checkBadgeRequirements();
  }

  @override
  void dispose() {
    _coverLetterController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _checkApplicationStatus() async {
    final jobService = Get.find<JobService>();
    final applications = await jobService.getWorkerApplications();
    final hasApplied = applications.any((app) => app.jobId == widget.job.id);
    if (mounted) {
      setState(() => _hasApplied = hasApplied);
    }
  }

  void _checkBadgeRequirements() async {
    final authService = Get.find<AuthService>();
    final currentUser = authService.currentUser.value;
    if (currentUser == null) return;

    // Get worker profile
    final workerDoc = await Get.find<JobService>()
        ._firestore
        .collection('worker_profiles')
        .doc(currentUser.uid)
        .get();

    if (workerDoc.exists && mounted) {
      final worker = WorkerProfile.fromMap(workerDoc.data()!);
      setState(() {
        _meetsRequirements = _workerMeetsBadgeRequirement(worker, widget.job.trustedBadgeRequired);
      });
    }
  }

  bool _workerMeetsBadgeRequirement(WorkerProfile worker, TrustedBadgeRequirement requirement) {
    if (requirement == TrustedBadgeRequirement.none) return true;
    final workerBadge = worker.trustedBadge;
    switch (requirement) {
      case TrustedBadgeRequirement.none:
        return true;
      case TrustedBadgeRequirement.verified:
        return workerBadge == 'verified' || workerBadge == 'trusted' || workerBadge == 'premium';
      case TrustedBadgeRequirement.trusted:
        return workerBadge == 'trusted' || workerBadge == 'premium';
      case TrustedBadgeRequirement.premium:
        return workerBadge == 'premium';
    }
  }

  Future<void> _applyForJob() async {
    if (_hasApplied || _isApplying) return;

    setState(() => _isApplying = true);

    final jobService = Get.find<JobService>();
    final application = await jobService.applyForJob(
      jobId: widget.job.id,
      coverLetter: _coverLetterController.text.trim().isEmpty 
          ? null 
          : _coverLetterController.text.trim(),
      proposedSalary: _salaryController.text.trim().isEmpty 
          ? null 
          : _salaryController.text.trim(),
    );

    setState(() => _isApplying = false);

    if (application != null) {
      setState(() => _hasApplied = true);
      Get.back();
      Get.snackbar(
        'Success',
        'Your application has been submitted!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error',
        jobService.error.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                job.title,
                style: const TextStyle(fontSize: 16),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge & Urgent Tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (job.isUrgent)
                        _buildTag('Urgent', AppColors.error, Icons.flash_on),
                      if (job.trustedBadgeRequired != TrustedBadgeRequirement.none)
                        _buildBadgeTag(job.trustedBadgeRequired),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.paddingM),

                  // Company/Employer Info
                  Row(
                    children: [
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.employerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Posted ${dateFormat.format(job.createdAt)}',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Location
                  _buildInfoRow(Icons.location_on, '${job.city}${job.area != null ? ", ${job.area}" : ""}'),

                  // Salary
                  if (job.salaryMin != null || job.salaryMax != null)
                    _buildInfoRow(
                      Icons.attach_money,
                      '${_formatSalary(job.salaryMin)} - ${_formatSalary(job.salaryMax)} ${job.salaryType}',
                    ),

                  // Job Type
                  _buildInfoRow(Icons.work, _formatJobType(job.jobType)),

                  // Applicants
                  _buildInfoRow(Icons.people, '${job.applicantsCount} applicants'),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Description
                  const Text(
                    'Job Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  Text(
                    job.description,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.paddingL),

                  // Skills Required
                  const Text(
                    'Required Skills',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: job.requiredSkills.map((skill) {
                      return Chip(
                        label: Text(skill),
                        backgroundColor: AppColors.surface,
                      );
                    }).toList(),
                  ),

                  // Badge Requirement Notice
                  if (job.trustedBadgeRequired != TrustedBadgeRequirement.none) ...[
                    const SizedBox(height: AppDimensions.paddingL),
                    _buildBadgeRequirementNotice(),
                  ],

                  const SizedBox(height: AppDimensions.paddingXL),

                  // Application Form (if not applied)
                  if (!_hasApplied) ...[
                    const Text(
                      'Apply for this Job',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingM),

                    // Check if meets requirements
                    if (!_meetsRequirements)
                      _buildRequirementWarning()
                    else ...[
                      TextFormField(
                        controller: _coverLetterController,
                        decoration: InputDecoration(
                          hintText: 'Cover letter (optional)',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      TextFormField(
                        controller: _salaryController,
                        decoration: InputDecoration(
                          hintText: 'Expected salary (optional)',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ] else
                    _buildAppliedCard(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: !_hasApplied
          ? Container(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _meetsRequirements && !_isApplying 
                        ? _applyForJob 
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _meetsRequirements 
                          ? AppColors.primary 
                          : Colors.grey,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      ),
                    ),
                    child: _isApplying
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _meetsRequirements 
                                ? 'Apply Now' 
                                : 'Badge Requirement Not Met',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildTag(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeTag(TrustedBadgeRequirement requirement) {
    Color color;
    IconData icon;
    String text;

    switch (requirement) {
      case TrustedBadgeRequirement.verified:
        color = AppColors.info;
        icon = Icons.verified_outlined;
        text = 'Verified Required';
        break;
      case TrustedBadgeRequirement.trusted:
        color = AppColors.success;
        icon = Icons.verified;
        text = 'Trusted Required';
        break;
      case TrustedBadgeRequirement.premium:
        color = AppColors.accent;
        icon = Icons.workspace_premium;
        text = 'Premium Required';
        break;
      default:
        return const SizedBox.shrink();
    }

    return _buildTag(text, color, icon);
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeRequirementNotice() {
    final requirement = widget.job.trustedBadgeRequired;
    Color color;
    IconData icon;
    String title;
    String description;

    switch (requirement) {
      case TrustedBadgeRequirement.verified:
        color = AppColors.info;
        icon = Icons.verified_outlined;
        title = 'Verification Required';
        description = 'This job requires workers with verified phone and CNIC.';
        break;
      case TrustedBadgeRequirement.trusted:
        color = AppColors.success;
        icon = Icons.verified;
        title = 'Trusted Badge Required';
        description = 'This job requires workers with verified phone, CNIC, and police clearance.';
        break;
      case TrustedBadgeRequirement.premium:
        color = AppColors.accent;
        icon = Icons.workspace_premium;
        title = 'Premium Worker Required';
        description = 'This job requires highly rated workers with 80+ trust score and 5+ jobs completed.';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementWarning() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: AppColors.warning, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Requirements Not Met',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.job.badgeRequirementText,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Complete your profile verification to apply for this job.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppliedCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 48),
          const SizedBox(height: 12),
          const Text(
            'Application Submitted',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your application is pending review',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  String _formatSalary(int? salary) {
    if (salary == null) return '';
    final formatter = NumberFormat('#,###');
    return formatter.format(salary);
  }

  String _formatJobType(JobType type) {
    switch (type) {
      case JobType.fullTime:
        return 'Full Time';
      case JobType.partTime:
        return 'Part Time';
      case JobType.contract:
        return 'Contract';
      case JobType.dailyWage:
        return 'Daily Wage';
    }
  }
}
