import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message_model.dart';
import '../models/chat_room_model.dart';

abstract class ChatRepository {
  Stream<List<ChatRoomModel>> getChatRooms(String userId);
  Stream<List<MessageModel>> getMessages(String chatRoomId);
  Future<void> sendMessage(String chatRoomId, MessageModel message);
  Future<void> createChatRoom(ChatRoomModel chatRoom);
  Future<void> updateChatRoom(ChatRoomModel chatRoom);
  Future<void> deleteChatRoom(String chatRoomId);
  Future<ChatRoomModel?> getChatRoomById(String chatRoomId);
  Future<void> deleteMessage(String chatRoomId, String messageId);
  Future<void> updateMessage(
    String chatRoomId,
    String messageId,
    String newContent,
  );
}

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<ChatRoomModel>> getChatRooms(String userId) {
    return _firestore
        .collection('chat_rooms')
        .where('users', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatRoomModel.fromJson(doc.data()))
              .toList();
        });
  }

  @override
  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => MessageModel.fromJson(doc.data()))
              .toList();
        });
  }

  @override
  Future<void> sendMessage(String chatRoomId, MessageModel message) async {
    final messageRef = _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc();

    message.id = messageRef.id;
    await messageRef.set(message.toJson());

    await _firestore.collection('chat_rooms').doc(chatRoomId).update({
      'lastMessage': message.type == MessageType.text
          ? message.content
          : 'Sent a ${message.type.toString().split('.').last}',
      'lastMessageTime': message.createdAt?.millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> createChatRoom(ChatRoomModel chatRoom) async {
    await _firestore
        .collection('chat_rooms')
        .doc(chatRoom.id)
        .set(chatRoom.toJson());
  }

  @override
  Future<void> updateChatRoom(ChatRoomModel chatRoom) async {
    await _firestore
        .collection('chat_rooms')
        .doc(chatRoom.id)
        .update(chatRoom.toJson());
  }

  @override
  Future<void> deleteChatRoom(String chatRoomId) async {
    await _firestore.collection('chat_rooms').doc(chatRoomId).delete();
  }

  @override
  Future<ChatRoomModel?> getChatRoomById(String chatRoomId) async {
    final doc = await _firestore.collection('chat_rooms').doc(chatRoomId).get();
    if (doc.exists) {
      return ChatRoomModel.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<void> deleteMessage(String chatRoomId, String messageId) async {
    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  @override
  Future<void> updateMessage(
    String chatRoomId,
    String messageId,
    String newContent,
  ) async {
    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .doc(messageId)
        .update({'content': newContent});
  }
}
