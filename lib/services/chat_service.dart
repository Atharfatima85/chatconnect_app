import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Deterministic chat id so two users always land in the same conversation.
  String chatIdFor(String uidA, String uidB) {
    final ids = [uidA, uidB]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<ChatUser?> findUserByEmail(String email) async {
    final snap = await _db
        .collection('users')
        .where('emailLower', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ChatUser.fromMap(snap.docs.first.id, snap.docs.first.data());
  }

  Future<String> startChat(String myUid, ChatUser other) async {
    final chatId = chatIdFor(myUid, other.uid);
    final ref = _db.collection('chats').doc(chatId);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'participants': [myUid, other.uid],
        'lastMessage': '',
        'lastMessageAt': DateTime.now().toIso8601String(),
      });
    }
    return chatId;
  }

  Stream<List<ChatConversation>> streamConversations(String myUid) {
    return _db
        .collection('chats')
        .where('participants', arrayContains: myUid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .asyncMap((snap) async {
      final List<ChatConversation> result = [];
      for (final doc in snap.docs) {
        final data = doc.data();
        final participants = List<String>.from(data['participants'] ?? []);
        final otherId = participants.firstWhere((p) => p != myUid, orElse: () => '');
        String otherName = 'Unknown';
        if (otherId.isNotEmpty) {
          final userDoc = await _db.collection('users').doc(otherId).get();
          if (userDoc.exists) otherName = userDoc.data()?['name'] ?? 'Unknown';
        }
        result.add(ChatConversation(
          id: doc.id,
          participants: participants,
          lastMessage: data['lastMessage'] ?? '',
          lastMessageAt:
              DateTime.tryParse(data['lastMessageAt'] ?? '') ?? DateTime.now(),
          otherUserName: otherName,
          otherUserId: otherId,
        ));
      }
      return result;
    });
  }

  Stream<List<Message>> streamMessages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('sentAt')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Message.fromMap(d.id, d.data())).toList());
  }

  Future<void> sendMessage(String chatId, String senderId, String text) async {
    final now = DateTime.now();
    final msg = Message(
      id: now.microsecondsSinceEpoch.toString(),
      senderId: senderId,
      text: text,
      sentAt: now,
    );
    final chatRef = _db.collection('chats').doc(chatId);
    await chatRef.collection('messages').doc(msg.id).set(msg.toMap());
    await chatRef.update({
      'lastMessage': text,
      'lastMessageAt': now.toIso8601String(),
    });
  }
}
