/// Application status
enum ApplicationStatus {
  pending,
  viewed,
  shortListed,
  accepted,
  rejected,
  withdrawn,
  cancelled,
}

/// Source of application
enum ApplicationSource {
  direct,    // Direct application
  referred,  // Referred by someone
  invited,   // Employer invited worker
}

class ApplicationModel {
  final String id;
  final String jobId;
  final String workerId;
  final String employerId;
  final String? workerName;
  final String? workerProfileImage;
  final String? workerBadge; // 'none', 'verified', 'trusted', 'premium'
  final String? coverLetter;
  final String? proposedSalary;
  final String? availableFrom;
  final ApplicationStatus status;
  final ApplicationSource source;
  final bool badgeVerified; // Whether worker's badge meets job requirements
  final String? employerNotes;
  final DateTime? interviewDate;
  final String? interviewLocation;
  final DateTime? hiredAt;
  final DateTime? completedAt;
  final int ratingGiven;
  final String? reviewComment;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApplicationModel({
    required this.id,
    required this.jobId,
    required this.workerId,
    required this.employerId,
    this.workerName,
    this.workerProfileImage,
    this.workerBadge,
    this.coverLetter,
    this.proposedSalary,
    this.availableFrom,
    this.status = ApplicationStatus.pending,
    this.source = ApplicationSource.direct,
    this.badgeVerified = false,
    this.employerNotes,
    this.interviewDate,
    this.interviewLocation,
    this.hiredAt,
    this.completedAt,
    this.ratingGiven = 0,
    this.reviewComment,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if application is still active
  bool get isActive => [
    ApplicationStatus.pending,
    ApplicationStatus.viewed,
    ApplicationStatus.shortListed,
  ].contains(status);

  /// Check if worker was hired
  bool get isHired => status == ApplicationStatus.accepted || hiredAt != null;

  /// Check if job is completed
  bool get isCompleted => status == ApplicationStatus.accepted && completedAt != null;

  /// Get status display text
  String get statusText {
    switch (status) {
      case ApplicationStatus.pending:
        return 'Pending';
      case ApplicationStatus.viewed:
        return 'Viewed';
      case ApplicationStatus.shortListed:
        return 'Shortlisted';
      case ApplicationStatus.accepted:
        return 'Accepted';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.withdrawn:
        return 'Withdrawn';
      case ApplicationStatus.cancelled:
        return 'Cancelled';
    }
  }

  factory ApplicationModel.fromMap(Map<String, dynamic> map) {
    return ApplicationModel(
      id: map['id'] as String,
      jobId: map['job_id'] as String,
      workerId: map['worker_id'] as String,
      employerId: map['employer_id'] as String,
      workerName: map['worker_name'] as String?,
      workerProfileImage: map['worker_profile_image'] as String?,
      workerBadge: map['worker_badge'] as String?,
      coverLetter: map['cover_letter'] as String?,
      proposedSalary: map['proposed_salary'] as String?,
      availableFrom: map['available_from'] as String?,
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ApplicationStatus.pending,
      ),
      source: ApplicationSource.values.firstWhere(
        (e) => e.name == map['source'],
        orElse: () => ApplicationSource.direct,
      ),
      badgeVerified: map['badge_verified'] as bool? ?? false,
      employerNotes: map['employer_notes'] as String?,
      interviewDate: map['interview_date'] != null 
          ? DateTime.parse(map['interview_date'] as String) 
          : null,
      interviewLocation: map['interview_location'] as String?,
      hiredAt: map['hired_at'] != null 
          ? DateTime.parse(map['hired_at'] as String) 
          : null,
      completedAt: map['completed_at'] != null 
          ? DateTime.parse(map['completed_at'] as String) 
          : null,
      ratingGiven: map['rating_given'] as int? ?? 0,
      reviewComment: map['review_comment'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'job_id': jobId,
      'worker_id': workerId,
      'employer_id': employerId,
      'worker_name': workerName,
      'worker_profile_image': workerProfileImage,
      'worker_badge': workerBadge,
      'cover_letter': coverLetter,
      'proposed_salary': proposedSalary,
      'available_from': availableFrom,
      'status': status.name,
      'source': source.name,
      'badge_verified': badgeVerified,
      'employer_notes': employerNotes,
      'interview_date': interviewDate?.toIso8601String(),
      'interview_location': interviewLocation,
      'hired_at': hiredAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'rating_given': ratingGiven,
      'review_comment': reviewComment,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ApplicationModel copyWith({
    String? id,
    String? jobId,
    String? workerId,
    String? employerId,
    String? workerName,
    String? workerProfileImage,
    String? workerBadge,
    String? coverLetter,
    String? proposedSalary,
    String? availableFrom,
    ApplicationStatus? status,
    ApplicationSource? source,
    bool? badgeVerified,
    String? employerNotes,
    DateTime? interviewDate,
    String? interviewLocation,
    DateTime? hiredAt,
    DateTime? completedAt,
    int? ratingGiven,
    String? reviewComment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ApplicationModel(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      workerId: workerId ?? this.workerId,
      employerId: employerId ?? this.employerId,
      workerName: workerName ?? this.workerName,
      workerProfileImage: workerProfileImage ?? this.workerProfileImage,
      workerBadge: workerBadge ?? this.workerBadge,
      coverLetter: coverLetter ?? this.coverLetter,
      proposedSalary: proposedSalary ?? this.proposedSalary,
      availableFrom: availableFrom ?? this.availableFrom,
      status: status ?? this.status,
      source: source ?? this.source,
      badgeVerified: badgeVerified ?? this.badgeVerified,
      employerNotes: employerNotes ?? this.employerNotes,
      interviewDate: interviewDate ?? this.interviewDate,
      interviewLocation: interviewLocation ?? this.interviewLocation,
      hiredAt: hiredAt ?? this.hiredAt,
      completedAt: completedAt ?? this.completedAt,
      ratingGiven: ratingGiven ?? this.ratingGiven,
      reviewComment: reviewComment ?? this.reviewComment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
