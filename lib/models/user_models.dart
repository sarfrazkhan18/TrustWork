import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String id;
  final String phoneNumber;
  final String role; // 'employer' or 'worker'
  final String? fullName;
  final String? profileImageUrl;
  final String languagePref;
  final bool isActive;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.phoneNumber,
    required this.role,
    this.fullName,
    this.profileImageUrl,
    this.languagePref = 'en',
    this.isActive = true,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      phoneNumber: map['phone_number'] as String,
      role: map['role'] as String,
      fullName: map['full_name'] as String?,
      profileImageUrl: map['profile_image_url'] as String?,
      languagePref: map['language_pref'] as String? ?? 'en',
      isActive: map['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'role': role,
      'full_name': fullName,
      'profile_image_url': profileImageUrl,
      'language_pref': languagePref,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromFirebase(User user) {
    return UserModel(
      id: user.uid,
      phoneNumber: user.phoneNumber ?? '',
      role: 'employer', // Default, will be updated
      fullName: null,
      profileImageUrl: null,
      languagePref: 'en',
      isActive: true,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }
}

class EmployerProfile {
  final String id;
  final String userId;
  final String? companyName;
  final String? companyDescription;
  final String city;
  final String? area;
  final String? fullAddress;
  final double? latitude;
  final double? longitude;
  final String? profileImageUrl;
  final bool isVerified;
  final DateTime? verifiedAt;
  final int totalJobsPosted;
  final int totalWorkersHired;
  final double averageRating;
  final int totalReviews;
  final DateTime createdAt;
  final DateTime? updatedAt;

  EmployerProfile({
    required this.id,
    required this.userId,
    this.companyName,
    this.companyDescription,
    required this.city,
    this.area,
    this.fullAddress,
    this.latitude,
    this.longitude,
    this.profileImageUrl,
    this.isVerified = false,
    this.verifiedAt,
    this.totalJobsPosted = 0,
    this.totalWorkersHired = 0,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    required this.createdAt,
    this.updatedAt,
  });

  factory EmployerProfile.fromMap(Map<String, dynamic> map) {
    return EmployerProfile(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      companyName: map['company_name'] as String?,
      companyDescription: map['company_description'] as String?,
      city: map['city'] as String? ?? '',
      area: map['area'] as String?,
      fullAddress: map['full_address'] as String?,
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      profileImageUrl: map['profile_image_url'] as String?,
      isVerified: map['is_verified'] as bool? ?? false,
      verifiedAt: map['verified_at'] != null ? DateTime.parse(map['verified_at'] as String) : null,
      totalJobsPosted: map['total_jobs_posted'] as int? ?? 0,
      totalWorkersHired: map['total_workers_hired'] as int? ?? 0,
      averageRating: map['average_rating'] != null ? (map['average_rating'] as num).toDouble() : 0.0,
      totalReviews: map['total_reviews'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null ? DateTime.parse(map['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'company_name': companyName,
      'company_description': companyDescription,
      'city': city,
      'area': area,
      'full_address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'profile_image_url': profileImageUrl,
      'is_verified': isVerified,
      'verified_at': verifiedAt?.toIso8601String(),
      'total_jobs_posted': totalJobsPosted,
      'total_workers_hired': totalWorkersHired,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  EmployerProfile copyWith({
    String? id,
    String? userId,
    String? companyName,
    String? companyDescription,
    String? city,
    String? area,
    String? fullAddress,
    double? latitude,
    double? longitude,
    String? profileImageUrl,
    bool? isVerified,
    DateTime? verifiedAt,
    int? totalJobsPosted,
    int? totalWorkersHired,
    double? averageRating,
    int? totalReviews,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmployerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      companyDescription: companyDescription ?? this.companyDescription,
      city: city ?? this.city,
      area: area ?? this.area,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isVerified: isVerified ?? this.isVerified,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      totalJobsPosted: totalJobsPosted ?? this.totalJobsPosted,
      totalWorkersHired: totalWorkersHired ?? this.totalWorkersHired,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class WorkerProfile {
  final String id;
  final String oderId;
  final String? cnicNumber;
  final String? cnicFrontUrl;
  final String? cnicBackUrl;
  final DateTime? dateOfBirth;
  final String? gender;
  final String city;
  final String? area;
  final String? fullAddress;
  final double? latitude;
  final double? longitude;
  final List<String> skills;
  final int workExperienceYears;
  final String? bio;
  final String? audioIntroUrl;
  final bool isAvailable;
  final int? dailyRate;
  final int? monthlyRate;
  final List<String> workTypePreference;
  final DateTime? phoneVerifiedAt;
  final DateTime? cnicVerifiedAt;
  final String? cnicVerifiedBy;
  final String policeCheckStatus;
  final DateTime? policeCheckDate;
  final int trustScore;
  final int profileViews;
  final int jobsCompleted;
  final double averageRating;
  final int totalReviews;
  final DateTime createdAt;

  WorkerProfile({
    required this.id,
    required this.userId,
    this.cnicNumber,
    this.cnicFrontUrl,
    this.cnicBackUrl,
    this.dateOfBirth,
    this.gender,
    required this.city,
    this.area,
    this.fullAddress,
    this.latitude,
    this.longitude,
    this.skills = const [],
    this.workExperienceYears = 0,
    this.bio,
    this.audioIntroUrl,
    this.isAvailable = true,
    this.dailyRate,
    this.monthlyRate,
    this.workTypePreference = const ['full_time'],
    this.phoneVerifiedAt,
    this.cnicVerifiedAt,
    this.cnicVerifiedBy,
    this.policeCheckStatus = 'pending',
    this.policeCheckDate,
    this.trustScore = 0,
    this.profileViews = 0,
    this.jobsCompleted = 0,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    required this.createdAt,
  });

  bool get isPhoneVerified => phoneVerifiedAt != null;
  bool get isCnicVerified => cnicVerifiedAt != null;
  bool get isPoliceCleared => policeCheckStatus == 'approved';

  /// Calculate profile completion percentage
  int get profileCompletion {
    int completed = 0;
    int total = 8;
    
    // Basic info
    if (fullName != null && fullName!.isNotEmpty) completed++;
    if (cnicNumber != null && cnicNumber!.isNotEmpty) completed++;
    if (dateOfBirth != null) completed++;
    if (gender != null && gender!.isNotEmpty) completed++;
    if (city.isNotEmpty) completed++;
    if (area != null && area!.isNotEmpty) completed++;
    if (skills.isNotEmpty) completed++;
    if (bio != null && bio!.isNotEmpty) completed++;
    
    return ((completed / total) * 100).round();
  }

  /// Get missing fields for profile completion
  List<String> get missingFields {
    final missing = <String>[];
    
    if (fullName == null || fullName!.isEmpty) missing.add('Full Name');
    if (cnicNumber == null || cnicNumber!.isEmpty) missing.add('CNIC Number');
    if (dateOfBirth == null) missing.add('Date of Birth');
    if (gender == null || gender!.isEmpty) missing.add('Gender');
    if (city.isEmpty) missing.add('City');
    if (area == null || area!.isEmpty) missing.add('Area');
    if (skills.isEmpty) missing.add('Skills');
    if (bio == null || bio!.isEmpty) missing.add('Bio');
    
    return missing;
  }

  /// Trusted Badge Levels:
  /// - 'none': No verification
  /// - 'verified': Phone & CNIC verified
  /// - 'trusted': Phone, CNIC & Police check passed
  /// - 'premium': Highest trust score (80+) with 5+ jobs completed
  String get trustedBadge {
    if (trustScore >= 80 && jobsCompleted >= 5 && isPoliceCleared) {
      return 'premium';
    } else if (isPhoneVerified && isCnicVerified && isPoliceCleared) {
      return 'trusted';
    } else if (isPhoneVerified || isCnicVerified) {
      return 'verified';
    }
    return 'none';
  }

  bool get hasTrustedBadge => trustedBadge != 'none';

  factory WorkerProfile.fromMap(Map<String, dynamic> map) {
    return WorkerProfile(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      cnicNumber: map['cnic_number'] as String?,
      cnicFrontUrl: map['cnic_front_url'] as String?,
      cnicBackUrl: map['cnic_back_url'] as String?,
      dateOfBirth: map['date_of_birth'] != null
          ? DateTime.parse(map['date_of_birth'] as String)
          : null,
      gender: map['gender'] as String?,
      city: map['city'] as String? ?? '',
      area: map['area'] as String?,
      fullAddress: map['full_address'] as String?,
      latitude: map['latitude'] != null
          ? (map['latitude'] as num).toDouble()
          : null,
      longitude: map['longitude'] != null
          ? (map['longitude'] as num).toDouble()
          : null,
      skills: (map['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      workExperienceYears: map['work_experience_years'] as int? ?? 0,
      bio: map['bio'] as String?,
      audioIntroUrl: map['audio_intro_url'] as String?,
      isAvailable: map['is_available'] as bool? ?? true,
      dailyRate: map['daily_rate'] as int?,
      monthlyRate: map['monthly_rate'] as int?,
      workTypePreference:
          (map['work_type_preference'] as List<dynamic>?)
                  ?.map((e) => e as String)
                  .toList() ??
              ['full_time'],
      phoneVerifiedAt: map['phone_verified_at'] != null
          ? DateTime.parse(map['phone_verified_at'] as String)
          : null,
      cnicVerifiedAt: map['cnic_verified_at'] != null
          ? DateTime.parse(map['cnic_verified_at'] as String)
          : null,
      cnicVerifiedBy: map['cnic_verified_by'] as String?,
      policeCheckStatus: map['police_check_status'] as String? ?? 'pending',
      policeCheckDate: map['police_check_date'] != null
          ? DateTime.parse(map['police_check_date'] as String)
          : null,
      trustScore: map['trust_score'] as int? ?? 0,
      profileViews: map['profile_views'] as int? ?? 0,
      jobsCompleted: map['jobs_completed'] as int? ?? 0,
      averageRating: map['average_rating'] != null
          ? (map['average_rating'] as num).toDouble()
          : 0.0,
      totalReviews: map['total_reviews'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'cnic_number': cnicNumber,
      'cnic_front_url': cnicFrontUrl,
      'cnic_back_url': cnicBackUrl,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'city': city,
      'area': area,
      'full_address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'skills': skills,
      'work_experience_years': workExperienceYears,
      'bio': bio,
      'audio_intro_url': audioIntroUrl,
      'is_available': isAvailable,
      'daily_rate': dailyRate,
      'monthly_rate': monthlyRate,
      'work_type_preference': workTypePreference,
      'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
      'cnic_verified_at': cnicVerifiedAt?.toIso8601String(),
      'cnic_verified_by': cnicVerifiedBy,
      'police_check_status': policeCheckStatus,
      'police_check_date': policeCheckDate?.toIso8601String(),
      'trust_score': trustScore,
      'profile_views': profileViews,
      'jobs_completed': jobsCompleted,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'created_at': createdAt.toIso8601String(),
    };
  }

  WorkerProfile copyWith({
    String? id,
    String? userId,
    String? cnicNumber,
    String? cnicFrontUrl,
    String? cnicBackUrl,
    DateTime? dateOfBirth,
    String? gender,
    String? city,
    String? area,
    String? fullAddress,
    double? latitude,
    double? longitude,
    List<String>? skills,
    int? workExperienceYears,
    String? bio,
    String? audioIntroUrl,
    bool? isAvailable,
    int? dailyRate,
    int? monthlyRate,
    List<String>? workTypePreference,
    DateTime? phoneVerifiedAt,
    DateTime? cnicVerifiedAt,
    String? cnicVerifiedBy,
    String? policeCheckStatus,
    DateTime? policeCheckDate,
    int? trustScore,
    int? profileViews,
    int? jobsCompleted,
    double? averageRating,
    int? totalReviews,
    DateTime? createdAt,
  }) {
    return WorkerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cnicNumber: cnicNumber ?? this.cnicNumber,
      cnicFrontUrl: cnicFrontUrl ?? this.cnicFrontUrl,
      cnicBackUrl: cnicBackUrl ?? this.cnicBackUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      area: area ?? this.area,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      skills: skills ?? this.skills,
      workExperienceYears: workExperienceYears ?? this.workExperienceYears,
      bio: bio ?? this.bio,
      audioIntroUrl: audioIntroUrl ?? this.audioIntroUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      dailyRate: dailyRate ?? this.dailyRate,
      monthlyRate: monthlyRate ?? this.monthlyRate,
      workTypePreference: workTypePreference ?? this.workTypePreference,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      cnicVerifiedAt: cnicVerifiedAt ?? this.cnicVerifiedAt,
      cnicVerifiedBy: cnicVerifiedBy ?? this.cnicVerifiedBy,
      policeCheckStatus: policeCheckStatus ?? this.policeCheckStatus,
      policeCheckDate: policeCheckDate ?? this.policeCheckDate,
      trustScore: trustScore ?? this.trustScore,
      profileViews: profileViews ?? this.profileViews,
      jobsCompleted: jobsCompleted ?? this.jobsCompleted,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class Review {
  final String id;
  final String reviewerId;
  final String workerId;
  final int rating;
  final String? reviewText;
  final bool isEmployerReview;
  final String? jobId;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.reviewerId,
    required this.workerId,
    required this.rating,
    this.reviewText,
    this.isEmployerReview = true,
    this.jobId,
    required this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      id: map['id'] as String,
      reviewerId: map['reviewer_id'] as String,
      workerId: map['worker_id'] as String,
      rating: map['rating'] as int,
      reviewText: map['review_text'] as String?,
      isEmployerReview: map['is_employer_review'] as bool? ?? true,
      jobId: map['job_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reviewer_id': reviewerId,
      'worker_id': workerId,
      'rating': rating,
      'review_text': reviewText,
      'is_employer_review': isEmployerReview,
      'job_id': jobId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class SavedWorker {
  final String id;
  final String employerId;
  final String workerId;
  final String? notes;
  final DateTime createdAt;

  SavedWorker({
    required this.id,
    required this.employerId,
    required this.workerId,
    this.notes,
    required this.createdAt,
  });

  factory SavedWorker.fromMap(Map<String, dynamic> map) {
    return SavedWorker(
      id: map['id'] as String,
      employerId: map['employer_id'] as String,
      workerId: map['worker_id'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employer_id': employerId,
      'worker_id': workerId,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      type: map['type'] as String,
      data: map['data'] as Map<String, dynamic>?,
      isRead: map['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
