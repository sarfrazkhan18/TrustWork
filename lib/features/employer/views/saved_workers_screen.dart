import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/user_models.dart';
import '../../worker/views/worker_detail_screen.dart';

class SavedWorkersScreen extends StatefulWidget {
  const SavedWorkersScreen({super.key});

  @override
  State<SavedWorkersScreen> createState() => _SavedWorkersScreenState();
}

class _SavedWorkersScreenState extends State<SavedWorkersScreen> {
  List<Map<String, dynamic>> _savedWorkers = [];
  bool _isLoading = true;
  String _sortBy = 'recent'; // recent, rating, price

  @override
  void initState() {
    super.initState();
    _loadSavedWorkers();
  }

  Future<void> _loadSavedWorkers() async {
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('saved_workers')
          .where('employer_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      final List<Map<String, dynamic>> workers = [];

      for (final doc in snapshot.docs) {
        final workerId = doc.data()['worker_id'] as String;
        
        final workerSnapshot = await FirebaseFirestore.instance
            .collection('worker_profiles')
            .doc(workerId)
            .get();

        if (workerSnapshot.exists) {
          final workerProfile = WorkerProfile.fromMap(workerSnapshot.data()!);
          
          // Get user data for name
          final userSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(workerId)
              .get();
          
          String? fullName;
          String? profileImageUrl;
          
          if (userSnapshot.exists) {
            fullName = userSnapshot.data()?['full_name'] as String?;
            profileImageUrl = userSnapshot.data()?['profile_image_url'] as String?;
          }

          workers.add({
            'id': doc.id,
            'worker_id': workerId,
            'notes': doc.data()['notes'],
            'created_at': doc.data()['created_at'],
            'profile': workerProfile,
            'full_name': fullName ?? 'Worker',
            'profile_image_url': profileImageUrl,
          });
        }
      }

      setState(() {
        _savedWorkers = workers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load saved workers');
    }
  }

  Future<void> _removeSavedWorker(String savedWorkerId, String workerId) async {
    try {
      await FirebaseFirestore.instance
          .collection('saved_workers')
          .doc(savedWorkerId)
          .delete();

      // Also update worker profile to remove from saved count
      // This is optional based on your requirements

      setState(() {
        _savedWorkers.removeWhere((w) => w['id'] == savedWorkerId);
      });

      Get.snackbar(
        'Removed',
        'Worker removed from saved list',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove worker');
    }
  }

  List<Map<String, dynamic>> _getSortedWorkers() {
    final workers = List<Map<String, dynamic>>.from(_savedWorkers);
    
    switch (_sortBy) {
      case 'rating':
        workers.sort((a, b) {
          final aRating = (a['profile'] as WorkerProfile).averageRating;
          final bRating = (b['profile'] as WorkerProfile).averageRating;
          return bRating.compareTo(aRating);
        });
        break;
      case 'price':
        workers.sort((a, b) {
          final aRate = (a['profile'] as WorkerProfile).dailyRate ?? 0;
          final bRate = (b['profile'] as WorkerProfile).dailyRate ?? 0;
          return aRate.compareTo(bRate);
        });
        break;
      case 'recent':
      default:
        // Already sorted by recent
        break;
    }
    
    return workers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Saved Workers'),
        backgroundColor: AppColors.background,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _sortBy = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'recent',
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: _sortBy == 'recent' 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Recently Added'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'rating',
                child: Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: _sortBy == 'rating' 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Highest Rated'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'price',
                child: Row(
                  children: [
                    Icon(
                      Icons.attach_money,
                      color: _sortBy == 'price' 
                          ? AppColors.primary 
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Lowest Price'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savedWorkers.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadSavedWorkers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppDimensions.paddingM),
                    itemCount: _getSortedWorkers().length,
                    itemBuilder: (context, index) {
                      final worker = _getSortedWorkers()[index];
                      return _buildWorkerCard(worker);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80,
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          const Text(
            'No saved workers yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingS),
          const Text(
            'Tap the heart icon on any profile\nto save them here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerCard(Map<String, dynamic> worker) {
    final profile = worker['profile'] as WorkerProfile;
    final fullName = worker['full_name'] as String?;
    final profileImageUrl = worker['profile_image_url'] as String?;
    final notes = worker['notes'] as String?;

    return Dismissible(
      key: Key(worker['id'] as String),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppDimensions.paddingL),
        color: AppColors.error,
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      confirmDismiss: (direction) async {
        return await Get.dialog<bool>(
          AlertDialog(
            title: const Text('Remove Worker'),
            content: const Text('Remove this worker from your saved list?'),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        _removeSavedWorker(worker['id'] as String, worker['worker_id'] as String);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          onTap: () {
            Get.to(() => WorkerDetailScreen(workerProfile: profile));
          },
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Row(
              children: [
                // Profile Image
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.surface,
                      backgroundImage: profileImageUrl != null
                          ? NetworkImage(profileImageUrl)
                          : null,
                      child: profileImageUrl == null
                          ? const Icon(Icons.person, size: 30)
                          : null,
                    ),
                    if (profile.isAvailable)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppDimensions.paddingM),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fullName ?? 'Worker',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (profile.hasTrustedBadge)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.verified.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified,
                                    size: 12,
                                    color: AppColors.verified,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.verified,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Skills
                      Text(
                        profile.skills.join(', '),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Rating and Rate
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 14,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            profile.averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            ' (${profile.totalReviews})',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (profile.dailyRate != null) ...[
                            const Icon(
                              Icons.attach_money,
                              size: 14,
                              color: AppColors.success,
                            ),
                            Text(
                              '${profile.dailyRate}/day',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (notes != null && notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Note: $notes',
                          style: TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textSecondary.withOpacity(0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // Actions
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: AppColors.error,
                      ),
                      onPressed: () {
                        _removeSavedWorker(
                          worker['id'] as String, 
                          worker['worker_id'] as String
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        Get.to(() => WorkerDetailScreen(workerProfile: profile));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Helper function to save a worker (can be called from worker detail screen)
class SavedWorkersService {
  static Future<void> saveWorker({
    required String employerId,
    required String workerId,
    String? notes,
  }) async {
    final db = FirebaseFirestore.instance;
    
    // Check if already saved
    final existing = await db
        .collection('saved_workers')
        .where('employer_id', isEqualTo: employerId)
        .where('worker_id', isEqualTo: workerId)
        .get();

    if (existing.docs.isNotEmpty) {
      return; // Already saved
    }

    await db.collection('saved_workers').add({
      'employer_id': employerId,
      'worker_id': workerId,
      'notes': notes,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<bool> isSaved(String employerId, String workerId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('saved_workers')
        .where('employer_id', isEqualTo: employerId)
        .where('worker_id', isEqualTo: workerId)
        .get();
    
    return snapshot.docs.isNotEmpty;
  }
}
