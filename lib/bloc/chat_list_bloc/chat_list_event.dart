part of 'chat_list_bloc.dart';

abstract class ChatListEvent extends Equatable {
  const ChatListEvent();
  @override
  List<Object?> get props =>[];
}
class SearchUsers extends ChatListEvent{
  final String query;

  final String currentUserId;
  const SearchUsers(this.query, this.currentUserId);

  @override
  List<Object?> get props => [query,currentUserId];
}

class LoadRecentChats extends ChatListEvent{
  final String currentUserId;

  const LoadRecentChats(this.currentUserId);
  @override
  List<Object?> get props => [currentUserId];

}

class SelectChat extends ChatListEvent{
  final String chatId;
  final UserModel user ;

  const SelectChat({
    required this.chatId,
    required this.user,
  });

  @override
  List<Object?> get props => [chatId, user];
}