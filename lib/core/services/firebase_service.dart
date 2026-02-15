import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Service Helper
/// Provides convenient access to Firestore collections and Storage
class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore Collections
  static CollectionReference get users => _firestore.collection('users');
  static CollectionReference get workerProfiles => _firestore.collection('worker_profiles');
  static CollectionReference get reviews => _firestore.collection('reviews');
  static CollectionReference get savedWorkers => _firestore.collection('saved_workers');
  static CollectionReference get notifications => _firestore.collection('notifications');
  static CollectionReference get jobs => _firestore.collection('jobs');
  static CollectionReference get applications => _firestore.collection('applications');

  // Storage
  static Reference get profileImages => _storage.ref().child('profile_images');
  static Reference get cnicImages => _storage.ref().child('cnic_images');
  static Reference get audioFiles => _storage.ref().child('audio_files');

  // Auth
  static FirebaseAuth get auth => _auth;
  static User? get currentUser => _auth.currentUser;
  static String? get currentUserId => _auth.currentUser?.uid;

  // Helper methods
  static Future<DocumentSnapshot> getUser(String userId) async {
    return await users.doc(userId).get();
  }

  static Future<DocumentSnapshot> getWorkerProfile(String profileId) async {
    return await workerProfiles.doc(profileId).get();
  }

  static Future<List<QueryDocumentSnapshot>> getWorkersByCity(String city) async {
    final snapshot = await workerProfiles.where('city', isEqualTo: city).get();
    return snapshot.docs;
  }

  static Future<List<QueryDocumentSnapshot>> getWorkersBySkill(String skill) async {
    final snapshot = await workerProfiles.where('skills', arrayContains: skill).get();
    return snapshot.docs;
  }

  static Future<List<QueryDocumentSnapshot>> getTopRatedWorkers({int limit = 10}) async {
    final snapshot = await workerProfiles
        .orderBy('average_rating', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs;
  }

  static Future<void> updateWorkerProfile(String profileId, Map<String, dynamic> data) async {
    await workerProfiles.doc(profileId).update(data);
  }

  static Future<void> createWorkerProfile(String userId, Map<String, dynamic> data) async {
    await workerProfiles.doc(userId).set(data);
  }

  // Storage helpers
  static Future<String> uploadProfileImage(String userId, List<int> imageBytes) async {
    final ref = profileImages.child('$userId.jpg');
    await ref.putData(
      FirebaseStorage.bytes(imageBytes),
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await ref.getDownloadURL();
  }

  static Future<String> uploadCnicImage(String userId, String type, List<int> imageBytes) async {
    final ref = cnicImages.child('$userId$type.jpg');
    await ref.putData(
      FirebaseStorage.bytes(imageBytes),
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await ref.getDownloadURL();
  }
}
