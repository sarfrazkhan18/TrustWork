import 'package:cloud_firestore/cloud_firestore.dart';

/// Job types available in the app
enum JobType {
  fullTime,
  partTime,
  contract,
  dailyWage,
}

/// Job status
enum JobStatus {
  open,
  inProgress,
  completed,
  cancelled,
  expired,
}

/// Trusted Badge requirement for job postings
enum TrustedBadgeRequirement {
  none,
  verified,    // Phone or CNIC verified
  trusted,    // Phone, CNIC & Police check
  premium,    // Highest trust score with jobs completed
}

class JobModel {
  final String id;
  final String employerId;
  final String employerName;
  final String? employerProfileImage;
  final String title;
  final String description;
  final List<String> requiredSkills;
  final String city;
  final String? area;
  final String? fullAddress;
  final double? latitude;
  final double? longitude;
  final int? salaryMin;
  final int? salaryMax;
  final String salaryType; // 'daily', 'monthly', 'fixed'
  final JobType jobType;
  final JobStatus status;
  final TrustedBadgeRequirement trustedBadgeRequired;
  final int applicantsCount;
  final int hiredCount;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isUrgent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? expiresAt;

  JobModel({
    required this.id,
    required this.employerId,
    required this.employerName,
    this.employerProfileImage,
    required this.title,
    required this.description,
    required this.requiredSkills,
    required this.city,
    this.area,
    this.fullAddress,
    this.latitude,
    this.longitude,
    this.salaryMin,
    this.salaryMax,
    this.salaryType = 'monthly',
    this.jobType = JobType.fullTime,
    this.status = JobStatus.open,
    this.trustedBadgeRequired = TrustedBadgeRequirement.none,
    this.applicantsCount = 0,
    this.hiredCount = 0,
    required this.startDate,
    this.endDate,
    this.isUrgent = false,
    required this.createdAt,
    required this.updatedAt,
    this.expiresAt,
  });

  /// Check if this job requires a trusted badge
  bool get requiresTrustedBadge => trustedBadgeRequired != TrustedBadgeRequirement.none;

  /// Get human-readable badge requirement
  String get badgeRequirementText {
    switch (trustedBadgeRequired) {
      case TrustedBadgeRequirement.none:
        return 'No verification required';
      case TrustedBadgeRequirement.verified:
        return 'Verified worker required';
      case TrustedBadgeRequirement.trusted:
        return 'Trusted worker required';
      case TrustedBadgeRequirement.premium:
        return 'Premium worker required';
    }
  }

  factory JobModel.fromMap(Map<String, dynamic> map) {
    return JobModel(
      id: map['id'] as String,
      employerId: map['employer_id'] as String,
      employerName: map['employer_name'] as String? ?? '',
      employerProfileImage: map['employer_profile_image'] as String?,
      title: map['title'] as String,
      description: map['description'] as String,
      requiredSkills: List<String>.from(map['required_skills'] ?? []),
      city: map['city'] as String,
      area: map['area'] as String?,
      fullAddress: map['full_address'] as String?,
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      salaryMin: map['salary_min'] as int?,
      salaryMax: map['salary_max'] as int?,
      salaryType: map['salary_type'] as String? ?? 'monthly',
      jobType: JobType.values.firstWhere(
        (e) => e.name == map['job_type'],
        orElse: () => JobType.fullTime,
      ),
      status: JobStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => JobStatus.open,
      ),
      trustedBadgeRequired: TrustedBadgeRequirement.values.firstWhere(
        (e) => e.name == map['trusted_badge_required'],
        orElse: () => TrustedBadgeRequirement.none,
      ),
      applicantsCount: map['applicants_count'] as int? ?? 0,
      hiredCount: map['hired_count'] as int? ?? 0,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: map['end_date'] != null ? DateTime.parse(map['end_date'] as String) : null,
      isUrgent: map['is_urgent'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      expiresAt: map['expires_at'] != null ? DateTime.parse(map['expires_at'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employer_id': employerId,
      'employer_name': employerName,
      'employer_profile_image': employerProfileImage,
      'title': title,
      'description': description,
      'required_skills': requiredSkills,
      'city': city,
      'area': area,
      'full_address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'salary_min': salaryMin,
      'salary_max': salaryMax,
      'salary_type': salaryType,
      'job_type': jobType.name,
      'status': status.name,
      'trusted_badge_required': trustedBadgeRequired.name,
      'applicants_count': applicantsCount,
      'hired_count': hiredCount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_urgent': isUrgent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  JobModel copyWith({
    String? id,
    String? employerId,
    String? employerName,
    String? employerProfileImage,
    String? title,
    String? description,
    List<String>? requiredSkills,
    String? city,
    String? area,
    String? fullAddress,
    double? latitude,
    double? longitude,
    int? salaryMin,
    int? salaryMax,
    String? salaryType,
    JobType? jobType,
    JobStatus? status,
    TrustedBadgeRequirement? trustedBadgeRequired,
    int? applicantsCount,
    int? hiredCount,
    DateTime? startDate,
    DateTime? endDate,
    bool? isUrgent,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? expiresAt,
  }) {
    return JobModel(
      id: id ?? this.id,
      employerId: employerId ?? this.employerId,
      employerName: employerName ?? this.employerName,
      employerProfileImage: employerProfileImage ?? this.employerProfileImage,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      city: city ?? this.city,
      area: area ?? this.area,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      salaryMin: salaryMin ?? this.salaryMin,
      salaryMax: salaryMax ?? this.salaryMax,
      salaryType: salaryType ?? this.salaryType,
      jobType: jobType ?? this.jobType,
      status: status ?? this.status,
      trustedBadgeRequired: trustedBadgeRequired ?? this.trustedBadgeRequired,
      applicantsCount: applicantsCount ?? this.applicantsCount,
      hiredCount: hiredCount ?? this.hiredCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isUrgent: isUrgent ?? this.isUrgent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
