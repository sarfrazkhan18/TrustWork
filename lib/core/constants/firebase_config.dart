/// Firebase Configuration for TrustWork Pakistan
/// 
/// SETUP INSTRUCTIONS:
/// 
/// 1. Create a Firebase project:
///    - Go to https://console.firebase.google.com
///    - Create new project "trustwork-pakistan"
///    - Enable Authentication (Phone provider)
///    - Enable Cloud Firestore
///    - Enable Storage
/// 
/// 2. For Android:
///    - Download google-services.json from Firebase Console
///    - Place it in: android/app/google-services.json
///    - Add google-services plugin to android/build.gradle:
///        classpath 'com.google.gms:google-services:4.4.0'
///    - Add to android/app/build.gradle:
///        apply plugin: 'com.google.gms.google-services'
/// 
/// 3. For iOS:
///    - Download GoogleService-Info.plist
///    - Place in ios/Runner/
/// 
/// 4. Update this file with your Firebase config values
/// 
/// FREE TIER LIMITS (Generous for startups):
/// - Firebase,000 SMS Auth: 10/month FREE
/// - Cloud Firestore: 1GB storage, 50K reads/day FREE
/// - Firebase Storage: 5GB FREE
/// - Cloud Messaging: Unlimited FREE
/// - Firebase Analytics: Unlimited FREE

class FirebaseConfig {
  // Replace with your actual Firebase project values
  // Get these from: Firebase Console > Project Settings
  
  static const String apiKey = 'YOUR_API_KEY';
  static const String appId = 'YOUR_APP_ID';
  static const String messagingSenderId = 'YOUR_SENDER_ID';
  static const String projectId = 'trustwork-pakistan';
  static const String storageBucket = 'YOUR_STORAGE_BUCKET';
  
  // Database URL (for Firestore)
  static const String databaseUrl = 'https://YOUR_PROJECT_ID.firebaseio.com';
}

/// Firestore Collections
class FirestoreCollections {
  static const String users = 'users';
  static const String workerProfiles = 'worker_profiles';
  static const String reviews = 'reviews';
  static const String savedWorkers = 'saved_workers';
  static const String notifications = 'notifications';
  static const String jobs = 'jobs';
  static const String applications = 'applications';
}

/// Storage Paths
class StoragePaths {
  static const String profileImages = 'profile_images';
  static const String cnicImages = 'cnic_images';
  static const String audioFiles = 'audio_files';
}
