import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  /// Initialize Firebase Cloud Messaging
  static Future<void> initialize() async {
    // Request permission for iOS
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Notification permission granted');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      print('Notification provisional permission granted');
    } else {
      print('Notification permission denied');
    }

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');
    
    // Save token to Firestore
    await _saveTokenToFirestore(token);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Handle when app is opened from terminated state
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleInitialMessage(initialMessage);
    }
  }

  /// Save FCM token to Firestore
  static Future<void> _saveTokenToFirestore(String? token) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null || token == null) return;

    await FirebaseFirestore.instance.collection('fcm_tokens').doc(userId).set({
      'token': token,
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
      'platform': 'android', // Could be dynamic
    });
  }

  /// Handle foreground messages
  static void _handleForegroundMessage(RemoteMessage message) {
    print('Received foreground message: ${message.messageId}');
    
    final title = message.notification?.title ?? 'Notification';
    final body = message.notification?.body ?? '';
    
    // Show local notification or in-app notification
    // You can integrate with flutter_local_notifications here
    
    // Save to notifications collection
    _saveNotificationToFirestore(message);
  }

  /// Handle when app is opened from notification (background)
  static void _handleMessageOpenedApp(RemoteMessage message) {
    print('Message opened app: ${message.messageId}');
    _navigateToScreen(message);
  }

  /// Handle initial message (terminated state)
  static void _handleInitialMessage(RemoteMessage message) {
    print('Initial message: ${message.messageId}');
    _navigateToScreen(message);
  }

  /// Navigate to appropriate screen based on notification data
  static void _navigateToScreen(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] as String?;
    
    // This would typically use GetX navigation
    // Example: Get.toNamed('/${data['screen']}');
    print('Navigate based on type: $type');
    print('Data: $data');
  }

  /// Save notification to Firestore
  static Future<void> _saveNotificationToFirestore(RemoteMessage message) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    await FirebaseFirestore.instance.collection('notifications').add({
      'user_id': userId,
      'title': message.notification?.title ?? '',
      'body': message.notification?.body ?? '',
      'type': message.data['type'] ?? 'general',
      'data': message.data,
      'is_read': false,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Subscribe to topic (for job alerts, etc.)
  static Future<void> subscribeToTopic(String topic) async {
    await _firebaseMessaging.subscribeToTopic(topic);
    print('Subscribed to topic: $topic');
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    await _firebaseMessaging.unsubscribeFromTopic(topic);
    print('Unsubscribed from topic: $topic');
  }

  /// Send notification to specific user (via Cloud Functions in production)
  static Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    // This typically requires Cloud Functions
    // For now, we'll save to notifications collection
    // and the app will poll for new notifications
    
    await FirebaseFirestore.instance.collection('notifications').add({
      'user_id': userId,
      'title': title,
      'body': body,
      'type': data?['type'] ?? 'general',
      'data': data,
      'is_read': false,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  /// Send job match notification to workers
  static Future<void> notifyJobMatch({
    required String workerId,
    required String jobTitle,
    required String employerName,
    required String jobId,
  }) async {
    await sendNotificationToUser(
      userId: workerId,
      title: 'New Job Match!',
      body: 'A new job "$jobTitle" matches your skills from $employerName',
      data: {
        'type': 'job_match',
        'job_id': jobId,
      },
    );
  }

  /// Send application status update to worker
  static Future<void> notifyApplicationStatus({
    required String workerId,
    required String jobTitle,
    required String status, // 'accepted', 'rejected'
    required String jobId,
  }) async {
    final statusText = status == 'accepted' ? 'accepted' : 'not accepted';
    await sendNotificationToUser(
      userId: workerId,
      title: 'Application Update',
      body: 'Your application for "$jobTitle" has been $statusText',
      data: {
        'type': 'application_status',
        'job_id': jobId,
        'status': status,
      },
    );
  }

  /// Send new message notification
  static Future<void> notifyNewMessage({
    required String userId,
    required String senderName,
    required String chatId,
  }) async {
    await sendNotificationToUser(
      userId: userId,
      title: 'New Message from $senderName',
      body: 'Tap to view the message',
      data: {
        'type': 'new_message',
        'chat_id': chatId,
      },
    );
  }

  /// Get unread notification count
  static Future<int> getUnreadCount(String userId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: userId)
        .where('is_read', isEqualTo: false)
        .get();
    
    return snapshot.docs.length;
  }

  /// Mark notification as read
  static Future<void> markAsRead(String notificationId) async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(notificationId)
        .update({'is_read': true});
  }

  /// Mark all notifications as read
  static Future<void> markAllAsRead(String userId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: userId)
        .where('is_read', isEqualTo: false)
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'is_read': true});
    }
    await batch.commit();
  }

  /// Delete old notifications (cleanup)
  static Future<void> cleanupOldNotifications(String userId, int daysOld) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: userId)
        .where('created_at', isLessThan: cutoffDate.toIso8601String())
        .get();

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
