import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/world_chat_message_model.dart';

abstract class WorldChatRepository {
  Stream<List<WorldChatMessageModel>> getMessages({int limit = 100});
  Future<void> sendMessage(WorldChatMessageModel message);
  Future<void> deleteMessage(String messageId);
  Future<void> updateMessage(String messageId, String newContent);
}

class WorldChatRepositoryImpl implements WorldChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<WorldChatMessageModel>> getMessages({int limit = 100}) {
    return _firestore
        .collection('world_chat_messages')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => WorldChatMessageModel.fromJson(doc.data()))
              .toList();
        });
  }

  @override
  Future<void> sendMessage(WorldChatMessageModel message) async {
    final messageRef = _firestore.collection('world_chat_messages').doc();

    message.id = messageRef.id;
    message.createdAt = DateTime.now();
    await messageRef.set(message.toJson());
  }

  @override
  Future<void> deleteMessage(String messageId) async {
    await _firestore.collection('world_chat_messages').doc(messageId).delete();
  }

  @override
  Future<void> updateMessage(String messageId, String newContent) async {
    await _firestore.collection('world_chat_messages').doc(messageId).update({
      'content': newContent,
    });
  }
}
