
import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../models/message_model.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
final String chatId;
final String currentUserId;

late final CollectionReference<Map<String, dynamic>> _messageRef;

StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
_messagesSubscription;

ChatBloc({
required this.chatId,
required this.currentUserId,
}) : super(ChatInitial()) {
_messageRef = FirebaseFirestore.instance
    .collection('chats')
    .doc(chatId)
    .collection('messages');

on<LoadMessagesEvent>(_onLoadMessages);
on<SendMessageEvent>(_onSendMessage);
on<DeleteMessageEvent>(_onDeleteMessage);
on<ClearChatEvent>(_onClearChat);
}

@override
Future<void> close() async {
await _messagesSubscription?.cancel();
return super.close();
}

Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
    ) async {
  emit(ChatLoading());

  await emit.forEach<QuerySnapshot<Map<String, dynamic>>>(
    _messageRef
        .orderBy('timestamp', descending: false)
        .limit(100)
        .snapshots(),
    onData: (snapshot) {
      final messages = snapshot.docs.map((doc) {
        return Message.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }).toList();

      return ChatLoaded(messages: messages);
    },
    onError: (error, stackTrace) {
      return ChatError(message: error.toString());
    },
  );
}
Future<void> _onSendMessage(
SendMessageEvent event,
Emitter<ChatState> emit,
) async {
try {
final now = DateTime.now();

final message = Message(
id: '',
text: event.text.trim(),
senderId: event.senderId,
timestamp: now,
);

final docRef = await _messageRef.add(message.toJson());

await docRef.update({
'id': docRef.id,
});

// update recent chats for both users
final currentUid = event.senderId;
final otherUid = chatId
    .split('_')
    .firstWhere((id) => id != currentUid);

final usersRef = FirebaseFirestore.instance.collection('users');

final currentUserDoc = await usersRef.doc(currentUid).get();
final otherUserDoc = await usersRef.doc(otherUid).get();

final currentUserData = currentUserDoc.data() ?? {};
final otherUserData = otherUserDoc.data() ?? {};

Future<void> updateRecentChats({
required String ownerId,
required String otherId,
required Map<String, dynamic> otherUser,
}) async {
final userRef = usersRef.doc(ownerId);
final userSnapshot = await userRef.get();

final data = userSnapshot.data() ?? {};
List<dynamic> recentChats = List.from(data['recentChats'] ?? []);

recentChats.removeWhere((chat) => chat['chatId'] == chatId);

recentChats.insert(0, {
'chatId': chatId,
'otherUserId': otherId,
'username': otherUser['username'] ?? '',
'photoURL': otherUser['photoURL'],
'lastMessage': event.text.trim(),
'timestamp': Timestamp.fromDate(now),
});

await userRef.update({
'recentChats': recentChats,
});
}

await updateRecentChats(
ownerId: currentUid,
otherId: otherUid,
otherUser: otherUserData,
);

await updateRecentChats(
ownerId: otherUid,
otherId: currentUid,
otherUser: currentUserData,
);
} catch (e) {
emit(ChatError(message: e.toString()));
}
}

Future<void> _onDeleteMessage(
DeleteMessageEvent event,
Emitter<ChatState> emit,
) async {
try {
await _messageRef.doc(event.messageId).delete();
} catch (e) {
emit(ChatError(message: 'Delete failed: $e'));
}
}

Future<void> _onClearChat(
ClearChatEvent event,
Emitter<ChatState> emit,
) async {
try {
emit(ChatLoading());

final snapshot = await _messageRef.get();
final batch = FirebaseFirestore.instance.batch();

for (final doc in snapshot.docs) {
batch.delete(doc.reference);
}

await batch.commit();

emit(ChatCleared());
} catch (e) {
emit(ChatError(message: e.toString()));
}
}
}
