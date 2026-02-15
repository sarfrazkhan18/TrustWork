import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../models/chat_model.dart';
import 'auth_service.dart';

class ChatService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = Get.find<AuthService>();
  final _uuid = const Uuid();

  // Observable states
  final RxList<ChatModel> chats = <ChatModel>[].obs;
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  // ==================== CHAT OPERATIONS ====================

  /// Create or get existing chat between two users
  Future<ChatModel?> getOrCreateChat({
    required String otherUserId,
    String? jobId,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) {
        error.value = 'User not authenticated';
        return null;
      }

      // Check if chat already exists
      final existingChat = await _firestore
          .collection('chats')
          .where('participant_ids', arrayContains: currentUser.uid)
          .get();

      ChatModel? chat;
      for (var doc in existingChat.docs) {
        final chatData = ChatModel.fromMap(doc.data());
        if (chatData.participantIds.contains(otherUserId)) {
          chat = chatData;
          break;
        }
      }

      // Create new chat if not exists
      if (chat == null) {
        final now = DateTime.now();
        final chatId = _uuid.v4();

        chat = ChatModel(
          id: chatId,
          participantIds: [currentUser.uid, otherUserId],
          jobId: jobId,
          lastMessage: '',
          lastMessageTime: now,
          unreadCounts: {
            currentUser.uid: 0,
            otherUserId: 0,
          },
          createdAt: now,
          updatedAt: now,
        );

        await _firestore.collection('chats').doc(chatId).set(chat.toMap());
      }

      return chat;
    } catch (e) {
      error.value = 'Failed to create chat: ${e.toString()}';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Get all chats for current user
  Future<List<ChatModel>> getChats() async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return [];

      final snapshot = await _firestore
          .collection('chats')
          .where('participant_ids', arrayContains: currentUser.uid)
          .orderBy('last_message_time', descending: true)
          .get();

      final result = snapshot.docs
          .map((doc) => ChatModel.fromMap(doc.data()))
          .toList();

      chats.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch chats: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Get or create chat and navigate to chat detail
  Future<ChatModel?> startChat({
    required String otherUserId,
    String? otherUserName,
    String? jobId,
  }) async {
    final chat = await getOrCreateChat(
      otherUserId: otherUserId,
      jobId: jobId,
    );

    if (chat != null) {
      // Refresh chat list
      await getChats();
    }

    return chat;
  }

  // ==================== MESSAGE OPERATIONS ====================

  /// Send a message
  Future<MessageModel?> sendMessage({
    required String chatId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final currentUser = _authService.currentUser.value;
      if (currentUser == null) {
        error.value = 'User not authenticated';
        return null;
      }

      // Get chat to find recipient
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (!chatDoc.exists) {
        error.value = 'Chat not found';
        return null;
      }

      final chat = ChatModel.fromMap(chatDoc.data()!);
      final now = DateTime.now();
      final messageId = _uuid.v4();

      final message = MessageModel(
        id: messageId,
        chatId: chatId,
        senderId: currentUser.uid,
        content: content,
        type: type,
        timestamp: now,
      );

      // Add message
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId)
          .set(message.toMap());

      // Update chat with last message
      final recipientId = chat.getOtherParticipantId(currentUser.uid);
      final updatedUnread = Map<String, int>.from(chat.unreadCounts);
      updatedUnread[recipientId] = (updatedUnread[recipientId] ?? 0) + 1;

      await _firestore.collection('chats').doc(chatId).update({
        'last_message': content,
        'last_message_time': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'unread_counts': updatedUnread,
      });

      // Refresh messages
      await getMessages(chatId);

      return message;
    } catch (e) {
      error.value = 'Failed to send message: ${e.toString()}';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Get messages for a chat
  Future<List<MessageModel>> getMessages(String chatId) async {
    try {
      isLoading.value = true;
      error.value = '';

      final snapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .get();

      final result = snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data()))
          .toList();

      messages.value = result;
      return result;
    } catch (e) {
      error.value = 'Failed to fetch messages: ${e.toString()}';
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Mark messages as read
  Future<void> markAsRead(String chatId) async {
    try {
      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return;

      // Get unread messages
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('sender_id', isNotEqualTo: currentUser.uid)
          .where('is_read', isEqualTo: false)
          .get();

      // Mark each as read
      final batch = _firestore.batch();
      final now = DateTime.now();

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {
          'is_read': true,
          'read_at': now.toIso8601String(),
        });
      }

      await batch.commit();

      // Reset unread count
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      if (chatDoc.exists) {
        final chat = ChatModel.fromMap(chatDoc.data()!);
        final updatedUnread = Map<String, int>.from(chat.unreadCounts);
        updatedUnread[currentUser.uid] = 0;

        await _firestore.collection('chats').doc(chatId).update({
          'unread_counts': updatedUnread,
        });
      }

      // Refresh
      await getChats();
    } catch (e) {
      error.value = 'Failed to mark as read: ${e.toString()}';
    }
  }

  /// Get total unread count
  Future<int> getTotalUnreadCount() async {
    try {
      final currentUser = _authService.currentUser.value;
      if (currentUser == null) return 0;

      final snapshot = await _firestore
          .collection('chats')
          .where('participant_ids', arrayContains: currentUser.uid)
          .get();

      int total = 0;
      for (var doc in snapshot.docs) {
        final chat = ChatModel.fromMap(doc.data());
        total += chat.getUnreadCount(currentUser.uid);
      }

      return total;
    } catch (e) {
      return 0;
    }
  }

  /// Delete chat
  Future<bool> deleteChat(String chatId) async {
    try {
      isLoading.value = true;

      // Delete all messages
      final messagesSnapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = _firestore.batch();
      for (var doc in messagesSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Delete chat
      await _firestore.collection('chats').doc(chatId).delete();

      chats.removeWhere((c) => c.id == chatId);
      return true;
    } catch (e) {
      error.value = 'Failed to delete chat: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
