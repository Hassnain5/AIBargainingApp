// import 'package:cloud_firestore/cloud_firestore.dart';
//
// import '../models/chat_message_model.dart';
//
// class ChatService {
//   final _firestore = FirebaseFirestore.instance;
//
//   Stream<List<ChatMessageModel>> listenMessages(String chatId) {
//     return _firestore
//         .collection('chats')
//         .doc(chatId)
//         .collection("messages")
//         .orderBy('createdAt', descending: false)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs
//           .map((doc) =>
//           ChatMessageModel.fromMap(doc.id, doc.data()))
//           // .toList();
//     // });
//   }
//
//   Future<void> sendMessage(
//       String chatId,
//       ChatMessageModel message,
//       ) async {
//     final chatRef =
//     _firestore.collection('chats').doc(chatId);
//
//     await chatRef.collection('messages').add(message.toMap());
//
//     await chatRef.set({
//       'participants': [message.authorId],
//       'lastMessage': message.text,
//       'lastMessageTime': message.createdAt,
//     }, SetOptions(merge: true));
//   }
//
// }
