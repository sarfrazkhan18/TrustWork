import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_models.dart';

class ReviewService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Submit a review for a worker
  Future<void> submitReview({
    required String workerId,
    required int rating,
    String? reviewText,
    String? jobId,
  }) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final reviewId = _db.collection('reviews').doc().id;
    final review = Review(
      id: reviewId,
      reviewerId: userId,
      workerId: workerId,
      rating: rating,
      reviewText: reviewText,
      isEmployerReview: true,
      jobId: jobId,
      createdAt: DateTime.now(),
    );

    await _db.collection('reviews').doc(reviewId).set(review.toMap());

    // Update worker's average rating
    await _updateWorkerRating(workerId);
  }

  /// Get all reviews for a worker
  Future<List<Review>> getWorkerReviews(String workerId) async {
    final snapshot = await _db
        .collection('reviews')
        .where('worker_id', isEqualTo: workerId)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Review.fromMap(doc.data()))
        .toList();
  }

  /// Get reviews by a specific reviewer
  Future<List<Review>> getReviewsByReviewer(String reviewerId) async {
    final snapshot = await _db
        .collection('reviews')
        .where('reviewer_id', isEqualTo: reviewerId)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Review.fromMap(doc.data()))
        .toList();
  }

  /// Check if user has already reviewed a worker (for a specific job)
  Future<bool> hasReviewed(String reviewerId, String workerId, String? jobId) async {
    QuerySnapshot snapshot;
    
    if (jobId != null) {
      snapshot = await _db
          .collection('reviews')
          .where('reviewer_id', isEqualTo: reviewerId)
          .where('worker_id', isEqualTo: workerId)
          .where('job_id', isEqualTo: jobId)
          .get();
    } else {
      snapshot = await _db
          .collection('reviews')
          .where('reviewer_id', isEqualTo: reviewerId)
          .where('worker_id', isEqualTo: workerId)
          .get();
    }

    return snapshot.docs.isNotEmpty;
  }

  /// Update worker's average rating
  Future<void> _updateWorkerRating(String workerId) async {
    final reviewsSnapshot = await _db
        .collection('reviews')
        .where('worker_id', isEqualTo: workerId)
        .get();

    if (reviewsSnapshot.docs.isEmpty) return;

    double totalRating = 0;
    for (final doc in reviewsSnapshot.docs) {
      totalRating += (doc.data()['rating'] as int).toDouble();
    }

    final averageRating = totalRating / reviewsSnapshot.docs.length;
    final totalReviews = reviewsSnapshot.docs.length;

    // Update worker profile
    await _db.collection('worker_profiles').doc(workerId).update({
      'average_rating': averageRating,
      'total_reviews': totalReviews,
    });
  }

  /// Get average rating for a worker
  Future<double> getWorkerAverageRating(String workerId) async {
    final doc = await _db.collection('worker_profiles').doc(workerId).get();
    if (!doc.exists) return 0.0;
    
    return (doc.data()?['average_rating'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total reviews count for a worker
  Future<int> getWorkerTotalReviews(String workerId) async {
    final doc = await _db.collection('worker_profiles').doc(workerId).get();
    if (!doc.exists) return 0;
    
    return (doc.data()?['total_reviews'] as int?) ?? 0;
  }

  /// Delete a review
  Future<void> deleteReview(String reviewId) async {
    final reviewDoc = await _db.collection('reviews').doc(reviewId).get();
    if (!reviewDoc.exists) return;

    final workerId = reviewDoc.data()?['worker_id'] as String?;
    
    await _db.collection('reviews').doc(reviewId).delete();
    
    if (workerId != null) {
      await _updateWorkerRating(workerId);
    }
  }

  /// Get rating distribution for a worker
  Future<Map<int, int>> getRatingDistribution(String workerId) async {
    final snapshot = await _db
        .collection('reviews')
        .where('worker_id', isEqualTo: workerId)
        .get();

    Map<int, int> distribution = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (final doc in snapshot.docs) {
      final rating = doc.data()['rating'] as int;
      distribution[rating] = (distribution[rating] ?? 0) + 1;
    }

    return distribution;
  }
}
