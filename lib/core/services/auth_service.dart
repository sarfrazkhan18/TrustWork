import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxString userRole = ''.obs;
  
  // For OTP verification
  String? _verificationId;
  int? _resendToken;

  @override
  void onInit() {
    super.onInit();
    _checkCurrentUser();

    // Listen to auth changes
    _auth.authStateChanges().listen((user) {
      currentUser.value = user;
      if (user != null) {
        _loadUserRole();
      }
    });
  }

  void _checkCurrentUser() {
    final user = _auth.currentUser;
    if (user != null) {
      currentUser.value = user;
      _loadUserRole();
    }
  }

  Future<void> _loadUserRole() async {
    if (currentUser.value == null) return;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(currentUser.value!.uid)
          .get();

      if (doc.exists) {
        userRole.value = doc.data()?['role'] ?? '';
      }
    } catch (e) {
      // User might not have a role yet
    }
  }

  /// Send OTP to the given phone number
  /// Format: Pakistan numbers should start with +92
  Future<bool> sendOTP(String phoneNumber) async {
    isLoading.value = true;
    error.value = '';

    try {
      // Format phone number to ensure +92 prefix
      String formattedPhone = phoneNumber;
      if (!phoneNumber.startsWith('+92')) {
        if (phoneNumber.startsWith('0')) {
          formattedPhone = '+92${phoneNumber.substring(1)}';
        } else {
          formattedPhone = '+$phoneNumber';
        }
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-sign in on Android
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          error.value = e.message ?? 'Verification failed';
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );

      // Wait a bit for codeSent callback
      await Future.delayed(const Duration(seconds: 2));
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
      return false;
    }
  }

  /// Verify the OTP code
  Future<bool> verifyOTP(String phoneNumber, String code) async {
    isLoading.value = true;
    error.value = '';

    try {
      if (_verificationId == null) {
        error.value = 'Please request a new code';
        isLoading.value = false;
        return false;
      }

      // Format phone number
      String formattedPhone = phoneNumber;
      if (!phoneNumber.startsWith('+92')) {
        if (phoneNumber.startsWith('0')) {
          formattedPhone = '+92${phoneNumber.substring(1)}';
        } else {
          formattedPhone = '+$phoneNumber';
        }
      }

      // Create credential with the code
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );

      final result = await _auth.signInWithCredential(credential);
      
      isLoading.value = false;

      if (result.user != null) {
        currentUser.value = result.user;
        return true;
      }

      error.value = 'Invalid verification code';
      return false;
    } catch (e) {
      isLoading.value = false;
      error.value = 'Invalid or expired verification code';
      return false;
    }
  }

  /// Create or update user profile in Firestore
  Future<bool> createUserProfile({
    required String role,
    String? fullName,
  }) async {
    if (currentUser.value == null) return false;

    isLoading.value = true;
    error.value = '';

    try {
      final userId = currentUser.value!.uid;
      final phoneNumber = currentUser.value!.phone ?? '';

      // Check if user exists
      final docRef = _firestore.collection('users').doc(userId);
      final doc = await docRef.get();

      if (!doc.exists) {
        // Create new user record
        await docRef.set({
          'id': userId,
          'phone_number': phoneNumber,
          'role': role,
          'full_name': fullName,
          'language_pref': StorageService.getLanguage(),
          'is_active': true,
          'created_at': FieldValue.serverTimestamp(),
        });
      } else {
        // Update existing user
        await docRef.update({
          'role': role,
          'full_name': fullName,
        });
      }

      userRole.value = role;
      isLoading.value = false;
      return true;
    } catch (e) {
      isLoading.value = false;
      error.value = e.toString();
      return false;
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    await _auth.signOut();
    currentUser.value = null;
    userRole.value = '';
    StorageService.clearAll();
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  /// Update user data in Firestore
  Future<bool> updateUserData(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
      return true;
    } catch (e) {
      error.value = e.toString();
      return false;
    }
  }

  /// Get reference to Firestore collection
  CollectionReference get usersCollection => _firestore.collection('users');
  
  /// Get reference to worker profiles collection
  CollectionReference get workerProfilesCollection => _firestore.collection('worker_profiles');
  
  /// Get reference to reviews collection
  CollectionReference get reviewsCollection => _firestore.collection('reviews');
  
  /// Get reference to storage
  Reference get storageRef => _storage.ref();

  bool get isLoggedIn => currentUser.value != null;
  bool get isEmployer => userRole.value == 'employer';
  bool get isWorker => userRole.value == 'worker';
}

class LanguageService extends GetxService {
  final RxString currentLanguage = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    currentLanguage.value = StorageService.getLanguage();
  }

  void toggleLanguage() {
    if (currentLanguage.value == 'en') {
      currentLanguage.value = 'ur';
    } else {
      currentLanguage.value = 'en';
    }
    StorageService.setLanguage(currentLanguage.value);
    Get.updateLocale(Locale(currentLanguage.value, 'PK'));
  }

  void setLanguage(String language) {
    currentLanguage.value = language;
    StorageService.setLanguage(language);
    Get.updateLocale(Locale(language, language == 'ur' ? 'PK' : 'US'));
  }

  bool get isEnglish => currentLanguage.value == 'en';
  bool get isUrdu => currentLanguage.value == 'ur';
}
