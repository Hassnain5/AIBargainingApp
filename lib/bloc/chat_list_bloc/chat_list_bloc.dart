import 'package:ai_bargaining_app/models/recent_chats_model.dart';
import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../models/user_model.dart';

part 'chat_list_event.dart';
part 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  // final String currentUserId;
  final CollectionReference _userRef= FirebaseFirestore.instance.collection('users');

  ChatListBloc() : super(ChatListInitial()) {
    on<SearchUsers>(_onSearchUsers);
    on<LoadRecentChats>(_onLoadRecentChats);
    on<SelectChat>(_onSelectChat);

  }

  Future<void> _onSearchUsers(SearchUsers event, Emitter<ChatListState> emit) async {
    emit(ChatListLoading());
    try {
      final query = _userRef
          .where('username', isGreaterThanOrEqualTo: event.query)
          .where('username', isLessThanOrEqualTo: event.query)
          .where('id', isNotEqualTo: event.currentUserId)
          .limit(20)
          .snapshots();
      await emit.forEach(query, onData: (snapshot)=> ChatListLoaded(
          users: snapshot.docs.map((doc)=>
              UserModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id)
          ).toList(),

      ),
      onError: (_,__)=> ChatListError("Search Failed"),
      );

    }catch(e){
      emit(ChatListError(e.toString()));
    }
    }

  Future<void> _onLoadRecentChats(
      LoadRecentChats event,
      Emitter<ChatListState> emit,
      ) async {
    emit(ChatListLoading());

    try {
      final userDoc = await _userRef.doc(event.currentUserId).get();

      final data = userDoc.data() as Map<String, dynamic>?;
      final recentChats = data?['recentChats'] as List<dynamic>? ?? [];

      final chats = <RecentChat>[];

      for (final item in recentChats) {
        final map = Map<String, dynamic>.from(item);

        chats.add(
          RecentChat(
            chatId: map['chatId'] ?? '',
            otherUserId: map['otherUserId'] ?? '',
            username: map['username'] ?? '',
            photoURL: map['photoURL'],
            lastMessage: map['lastMessage'] ?? '',
            timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
          ),
        );
      }

      chats.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      emit(RecentChatsLoaded( chats: chats,));
    } catch (e) {
      emit(ChatListError(e.toString()));
    }
  }

  void _onSelectChat(SelectChat event, Emitter<ChatListState> emit) {
    emit(ChatSelected(event.chatId, event.user));
  }
}
