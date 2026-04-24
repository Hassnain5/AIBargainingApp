// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/chat_room_model.dart';
//
// class ChatListService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   Stream<List<ChatRoomModel>> getUserChats(String userId) {
//     return _firestore
//         .collection('chats')
//         .where('participants', arrayContains: userId)
//         .orderBy('lastMessageTime', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs
//           .map((doc) => ChatRoomModel.fromMap(doc.id, doc.data()))
//           .toList();
//     });
//   }
//
//   /// 🔥 Create new chat if no previous chats exist
//   Future<String> createChat({
//     required String currentUserId,
//     required String otherUserId,
//   }) async {
//     final docRef = _firestore.collection('chats').doc();
//
//     await docRef.set({
//       'participants': [currentUserId, otherUserId],
//       'lastMessage': '',
//       'lastMessageTime': FieldValue.serverTimestamp(),
//       'createdAt': FieldValue.serverTimestamp(),
//     });
//
//     return docRef.id;
//   }
// }
