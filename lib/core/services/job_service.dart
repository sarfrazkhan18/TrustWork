import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../models/job_model.dart';
import '../../models/application_model.dart';
import '../../models/user_models.dart';
import 'auth_service.dart';

class JobService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = Get.find<AuthService>();
  final _uuid = const Uuid();

  // Observable states
  final RxList<JobModel> jobs = <JobModel>[].obs;
  final RxList<JobModel> employerJobs = <JobModel>[].obs;
  final RxList<ApplicationModel> applications = <ApplicationModel>[].obs;
  final RxList<ApplicationModel> workerApplications = <ApplicationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // ==================== JOB OPERATIONS ====================

  /// Create a new job posting
  Future<JobModel?> createJob({
    required String title,
    required String description,
    required List<String> requiredSkills,
    required String city,
    String? area,
    String? fullAddress,
    double? latitude,
    double? longitude,
    int? salaryMin,
    int? salaryMax,
    String salaryType = 'monthly',
    JobType jobType = JobType.fullTime,
    TrustedBadgeRequirement trustedBadgeRequired = TrustedBadgeRequirement.none,
    DateTime? startDate,
    DateTime? endDate,
    bool isUrgent = false,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) {
        error.value = 'User not authenticated';
        return null;
      }

      final now = DateTime.now();
      final jobId = _uuid.v4();

      final job = JobModel(
        id: jobId,
        employerId: currentUser.uid,
        employerName: currentUser.displayName ?? 'Employer',
        employerProfileImage: currentUser.photoURL,
        title: title,
        description: description,
        requiredSkills: requiredSkills,
        city: city,
        area: area,
        fullAddress: fullAddress,
        latitude: latitude,
        longitude: longitude,
        salaryMin: salaryMin,
        salaryMax: salaryMax,
        salaryType: salaryType,
        jobType: jobType,
        trustedBadgeRequired: trustedBadgeRequired,
        startDate: startDate ?? now,
        endDate: endDate,
        isUrgent: isUrgent,
        createdAt: now,
        updatedAt: now,
        expiresAt: now.add(const Duration(days: 30)),
      );

      await _firestore.collection('jobs').doc(jobId).set(job.toMap());

      jobs.add(job);
      employerJobs.add(job);
      
      return job;
    } catch (e) {
      error.value = 'Failed to create job: ${e.toString()}';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Get all open jobs (with optional filters)
  Future<List<JobModel>> getJobs({
    String? city,
    String? skill,
    TrustedBadgeRequirement? badgeRequired,
    bool? isUrgent,
    int limit = 20,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      Query query = _firestore
          .collection('jobs')
          .where('status', equalTo: 'open')
          .orderBy('created_at', descending: true)
          .limit(limit);

      final snapshot = await query.get();
      List<JobModel> result = snapshot.docs
          .map((doc) => JobModel.fromMap(doc.data()))
          .toList();

      // Apply filters locally (Firestore limitations)
      if (city != null && city != 'All Cities') {
        result = result.where((job) => job.city == city).toList();
      }
      if (skill != null && skill != 'All') {
        result = result.where((job) => job.requiredSkills.contains(skill)).toList();
      }
      if (badgeRequired != null) {
        result = result.where((job) => job.trustedBadgeRequired == badgeRequired).toList();
      }
      if (isUrgent == true) {
        result = result.where((job) => job.isUrgent).toList();
      }

      jobs.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch jobs: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Get jobs for a specific employer
  Future<List<JobModel>> getEmployerJobs() async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return [];

      final snapshot = await _firestore
          .collection('jobs')
          .where('employer_id', equalTo: currentUser.uid)
          .orderBy('created_at', descending: true)
          .get();

      final result = snapshot.docs
          .map((doc) => JobModel.fromMap(doc.data()))
          .toList();

      employerJobs.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch employer jobs: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Get jobs matching worker's skills and badge level
  Future<List<JobModel>> getMatchingJobsForWorker(WorkerProfile worker) async {
    try {
      isLoading.value = true;
      error.value = '';

      // Get all open jobs
      final snapshot = await _firestore
          .collection('jobs')
          .where('status', equalTo: 'open')
          .orderBy('created_at', descending: true)
          .get();

      List<JobModel> result = snapshot.docs
          .map((doc) => JobModel.fromMap(doc.data()))
          .toList();

      // Filter by skills
      if (worker.skills.isNotEmpty) {
        result = result.where((job) {
          return job.requiredSkills.any((skill) => worker.skills.contains(skill));
        }).toList();
      }

      // Filter by badge requirement (worker can only apply if they meet badge requirement)
      result = result.where((job) {
        return _workerMeetsBadgeRequirement(worker, job.trustedBadgeRequired);
      }).toList();

      return result;
    } catch (e) {
      error.value = 'Failed to fetch matching jobs: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if worker meets badge requirement for a job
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

  /// Update a job
  Future<bool> updateJob(JobModel job) async {
    try {
      isLoading.value = true;
      error.value = '';

      final updatedJob = job.copyWith(updatedAt: DateTime.now());
      await _firestore.collection('jobs').doc(job.id).update(updatedJob.toMap());

      // Update local lists
      final index = jobs.indexWhere((j) => j.id == job.id);
      if (index != -1) jobs[index] = updatedJob;

      final empIndex = employerJobs.indexWhere((j) => j.id == job.id);
      if (empIndex != -1) employerJobs[empIndex] = updatedJob;

      return true;
    } catch (e) {
      error.value = 'Failed to update job: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete a job
  Future<bool> deleteJob(String jobId) async {
    try {
      isLoading.value = true;
      error.value = '';

      await _firestore.collection('jobs').doc(jobId).delete();

      jobs.removeWhere((j) => j.id == jobId);
      employerJobs.removeWhere((j) => j.id == jobId);

      return true;
    } catch (e) {
      error.value = 'Failed to delete job: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ==================== APPLICATION OPERATIONS ====================

  /// Apply for a job
  Future<ApplicationModel?> applyForJob({
    required String jobId,
    String? coverLetter,
    String? proposedSalary,
    String? availableFrom,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) {
        error.value = 'User not authenticated';
        return null;
      }

      // Get job details
      final jobDoc = await _firestore.collection('jobs').doc(jobId).get();
      if (!jobDoc.exists) {
        error.value = 'Job not found';
        return null;
      }
      final job = JobModel.fromMap(jobDoc.data()!);

      // Get worker profile
      final workerDoc = await _firestore
          .collection('worker_profiles')
          .doc(currentUser.uid)
          .get();
      
      WorkerProfile? worker;
      bool badgeVerified = false;
      
      if (workerDoc.exists) {
        worker = WorkerProfile.fromMap(workerDoc.data()!);
        badgeVerified = _workerMeetsBadgeRequirement(worker, job.trustedBadgeRequired);
      }

      // Check if already applied
      final existingApp = await _firestore
          .collection('applications')
          .where('job_id', equalTo: jobId)
          .where('worker_id', equalTo: currentUser.uid)
          .get();

      if (existingApp.docs.isNotEmpty) {
        error.value = 'You have already applied for this job';
        return null;
      }

      final now = DateTime.now();
      final appId = _uuid.v4();

      final application = ApplicationModel(
        id: appId,
        jobId: jobId,
        workerId: currentUser.uid,
        employerId: job.employerId,
        workerName: currentUser.displayName,
        workerProfileImage: currentUser.photoURL,
        workerBadge: worker?.trustedBadge,
        coverLetter: coverLetter,
        proposedSalary: proposedSalary,
        availableFrom: availableFrom,
        badgeVerified: badgeVerified,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore.collection('applications').doc(appId).set(application.toMap());

      // Update job applicant count
      await _firestore.collection('jobs').doc(jobId).update({
        'applicants_count': FieldValue.increment(1),
      });

      applications.add(application);
      workerApplications.add(application);

      return application;
    } catch (e) {
      error.value = 'Failed to apply for job: ${e.toString()}';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Get applications for a job (employer view)
  Future<List<ApplicationModel>> getJobApplications(String jobId) async {
    try {
      isLoading.value = true;
      error.value = '';

      final snapshot = await _firestore
          .collection('applications')
          .where('job_id', equalTo: jobId)
          .orderBy('created_at', descending: true)
          .get();

      final result = snapshot.docs
          .map((doc) => ApplicationModel.fromMap(doc.data()))
          .toList();

      return result;
    } catch (e) {
      error.value = 'Failed to fetch applications: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Get applications for a worker
  Future<List<ApplicationModel>> getWorkerApplications() async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return [];

      final snapshot = await _firestore
          .collection('applications')
          .where('worker_id', equalTo: currentUser.uid)
          .orderBy('created_at', descending: true)
          .get();

      final result = snapshot.docs
          .map((doc) => ApplicationModel.fromMap(doc.data()))
          .toList();

      workerApplications.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch applications: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Get all applications for employer's jobs
  Future<List<ApplicationModel>> getEmployerApplications() async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return [];

      final snapshot = await _firestore
          .collection('applications')
          .where('employer_id', equalTo: currentUser.uid)
          .orderBy('created_at', descending: true)
          .get();

      final result = snapshot.docs
          .map((doc) => ApplicationModel.fromMap(doc.data()))
          .toList();

      applications.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch applications: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Update application status
  Future<bool> updateApplicationStatus({
    required String applicationId,
    required ApplicationStatus newStatus,
    String? employerNotes,
    DateTime? interviewDate,
    String? interviewLocation,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final updateData = <String, dynamic>{
        'status': newStatus.name,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (employerNotes != null) {
        updateData['employer_notes'] = employerNotes;
      }
      if (interviewDate != null) {
        updateData['interview_date'] = interviewDate.toIso8601String();
      }
      if (interviewLocation != null) {
        updateData['interview_location'] = interviewLocation;
      }

      if (newStatus == ApplicationStatus.accepted) {
        updateData['hired_at'] = DateTime.now().toIso8601String();
      }

      await _firestore.collection('applications').doc(applicationId).update(updateData);

      // Update local list
      final index = applications.indexWhere((a) => a.id == applicationId);
      if (index != -1) {
        applications[index] = applications[index].copyWith(
          status: newStatus,
          employerNotes: employerNotes,
          interviewDate: interviewDate,
          interviewLocation: interviewLocation,
        );
      }

      return true;
    } catch (e) {
      error.value = 'Failed to update application: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Withdraw application (worker)
  Future<bool> withdrawApplication(String applicationId) async {
    return updateApplicationStatus(
      applicationId: applicationId,
      newStatus: ApplicationStatus.withdrawn,
    );
  }

  // ==================== HELPER METHODS ====================

  /// Get badge requirement options for UI
  static List<Map<String, dynamic>> getBadgeRequirements() {
    return [
      {'value': TrustedBadgeRequirement.none, 'label': 'No requirement'},
      {'value': TrustedBadgeRequirement.verified, 'label': 'Verified Worker'},
      {'value': TrustedBadgeRequirement.trusted, 'label': 'Trusted Worker'},
      {'value': TrustedBadgeRequirement.premium, 'label': 'Premium Worker'},
    ];
  }

  /// Get job type options for UI
  static List<Map<String, dynamic>> getJobTypes() {
    return [
      {'value': JobType.fullTime, 'label': 'Full Time'},
      {'value': JobType.partTime, 'label': 'Part Time'},
      {'value': JobType.contract, 'label': 'Contract'},
      {'value': JobType.dailyWage, 'label': 'Daily Wage'},
    ];
  }
}
