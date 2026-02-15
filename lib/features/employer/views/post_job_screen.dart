import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/job_service.dart';
import '../../../models/job_model.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  final _areaController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedCity = 'Lahore';
  String _salaryType = 'monthly';
  JobType _jobType = JobType.fullTime;
  TrustedBadgeRequirement _badgeRequirement = TrustedBadgeRequirement.none;
  bool _isUrgent = false;
  final List<String> _selectedSkills = [];
  bool _isLoading = false;

  final List<String> _cities = [
    'Lahore',
    'Karachi',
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
  ];

  final List<String> _skills = [
    'House Maid',
    'Driver',
    'Cook',
    'Electrician',
    'Plumber',
    'AC Technician',
    'Nanny',
    'Cleaner',
    'Mason',
    'Carpenter',
    'Gardener',
    'Security Guard',
    'Baby Sitter',
    'Elderly Care',
    'Office Boy',
  ];

  final List<Map<String, dynamic>> _salaryTypes = [
    {'value': 'daily', 'label': 'Daily'},
    {'value': 'monthly', 'label': 'Monthly'},
    {'value': 'fixed', 'label': 'Fixed Price'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submitJob() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSkills.isEmpty) {
(
      Get.snackbar        'Error',
        'Please select at least one skill',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    final jobService = Get.put(JobService());
    final job = await jobService.createJob(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      requiredSkills: _selectedSkills,
      city: _selectedCity,
      area: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
      fullAddress: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      salaryMin: int.tryParse(_salaryMinController.text),
      salaryMax: int.tryParse(_salaryMaxController.text),
      salaryType: _salaryType,
      jobType: _jobType,
      trustedBadgeRequired: _badgeRequirement,
      isUrgent: _isUrgent,
    );

    setState(() => _isLoading = false);

    if (job != null) {
      Get.back();
      Get.snackbar(
        'Success',
        'Job posted successfully!',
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Post a Job'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Job Title
              _buildSectionTitle('Job Title *'),
              const SizedBox(height: AppDimensions.paddingS),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration('e.g., Experienced House Maid Needed'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter job title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Description
              _buildSectionTitle('Job Description *'),
              const SizedBox(height: AppDimensions.paddingS),
              TextFormField(
                controller: _descriptionController,
                decoration: _inputDecoration('Describe the job responsibilities...'),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter job description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Skills Required
              _buildSectionTitle('Required Skills *'),
              const SizedBox(height: AppDimensions.paddingS),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _skills.map((skill) {
                  final isSelected = _selectedSkills.contains(skill);
                  return FilterChip(
                    label: Text(skill),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedSkills.add(skill);
                        } else {
                          _selectedSkills.remove(skill);
                        }
                      });
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                  );
                }).toList(),
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Location
              _buildSectionTitle('Location *'),
              const SizedBox(height: AppDimensions.paddingS),
              DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: _inputDecoration('Select City'),
                items: _cities.map((city) {
                  return DropdownMenuItem(value: city, child: Text(city));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCity = value!);
                },
              ),
              const SizedBox(height: AppDimensions.paddingM),
              TextFormField(
                controller: _areaController,
                decoration: _inputDecoration('Area/Neighborhood (optional)'),
              ),
              const SizedBox(height: AppDimensions.paddingM),
              TextFormField(
                controller: _addressController,
                decoration: _inputDecoration('Full Address (optional)'),
                maxLines: 2,
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Job Type
              _buildSectionTitle('Job Type'),
              const SizedBox(height: AppDimensions.paddingS),
              Wrap(
                spacing: 8,
                children: JobService.getJobTypes().map((type) {
                  return ChoiceChip(
                    label: Text(type['label'] as String),
                    selected: _jobType == type['value'],
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _jobType = type['value'] as JobType);
                      }
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Salary
              _buildSectionTitle('Salary Range'),
              const SizedBox(height: AppDimensions.paddingS),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMinController,
                      decoration: _inputDecoration('Min'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('-'),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMaxController,
                      decoration: _inputDecoration('Max'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _salaryType,
                    items: _salaryTypes.map((type) {
                      return DropdownMenuItem(
                        value: type['value'] as String,
                        child: Text(type['label'] as String),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _salaryType = value!);
                    },
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Trusted Badge Requirement (Important Feature)
              _buildSectionTitle('🏅 Trusted Badge Requirement'),
              const SizedBox(height: AppDimensions.paddingS),
              _buildBadgeRequirementSelector(),

              const SizedBox(height: AppDimensions.paddingM),

              // Urgent Job Toggle
              SwitchListTile(
                title: const Text('Mark as Urgent'),
                subtitle: const Text('Urgent jobs appear at the top of listings'),
                value: _isUrgent,
                onChanged: (value) => setState(() => _isUrgent = value),
                activeColor: AppColors.accent,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: AppDimensions.paddingXL),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Post Job',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              const SizedBox(height: AppDimensions.paddingL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingM,
      ),
    );
  }

  Widget _buildBadgeRequirementSelector() {
    final badgeOptions = JobService.getBadgeRequirements();
    
    return Column(
      children: badgeOptions.map((option) {
        final requirement = option['value'] as TrustedBadgeRequirement;
        final label = option['label'] as String;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            side: BorderSide(
              color: _badgeRequirement == requirement 
                  ? AppColors.primary 
                  : Colors.grey.shade300,
              width: _badgeRequirement == requirement ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: () => setState(() => _badgeRequirement = requirement),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Row(
                children: [
                  // Badge Icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getBadgeColor(requirement).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      _getBadgeIcon(requirement),
                      color: _getBadgeColor(requirement),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getBadgeDescription(requirement),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Radio
                  Radio<TrustedBadgeRequirement>(
                    value: requirement,
                    groupValue: _badgeRequirement,
                    onChanged: (value) {
                      setState(() => _badgeRequirement = value!);
                    },
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getBadgeColor(TrustedBadgeRequirement requirement) {
    switch (requirement) {
      case TrustedBadgeRequirement.none:
        return Colors.grey;
      case TrustedBadgeRequirement.verified:
        return AppColors.info;
      case TrustedBadgeRequirement.trusted:
        return AppColors.success;
      case TrustedBadgeRequirement.premium:
        return AppColors.accent;
    }
  }

  IconData _getBadgeIcon(TrustedBadgeRequirement requirement) {
    switch (requirement) {
      case TrustedBadgeRequirement.none:
        return Icons.circle_outlined;
      case TrustedBadgeRequirement.verified:
        return Icons.verified_outlined;
      case TrustedBadgeRequirement.trusted:
        return Icons.verified;
      case TrustedBadgeRequirement.premium:
        return Icons.workspace_premium;
    }
  }

  String _getBadgeDescription(TrustedBadgeRequirement requirement) {
    switch (requirement) {
      case TrustedBadgeRequirement.none:
        return 'Any worker can apply';
      case TrustedBadgeRequirement.verified:
        return 'Phone & CNIC verified workers only';
      case TrustedBadgeRequirement.trusted:
        return 'Verified + Police check cleared';
      case TrustedBadgeRequirement.premium:
        return 'High trust score (80+) with 5+ jobs completed';
    }
  }
}
