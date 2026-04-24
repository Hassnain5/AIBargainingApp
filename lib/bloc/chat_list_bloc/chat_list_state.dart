part of 'chat_list_bloc.dart';

abstract class ChatListState extends Equatable {
  const ChatListState();
  @override
  List<Object?> get props => [];
}

final class ChatListInitial extends ChatListState {

}

class ChatListLoading extends ChatListState {}

class ChatListLoaded extends ChatListState {
  final List<UserModel> users;

  const ChatListLoaded({required this.users});

  @override
  List<Object?> get props => [users];
}

class RecentChatsLoaded extends ChatListState{
  List <RecentChat> chats;

   RecentChatsLoaded({required this.chats});
  @override
  List<Object?> get props => [chats];
}
class ChatSelected extends ChatListState {
  final String chatId;
  final UserModel user;

  const ChatSelected(this.chatId, this.user);

  @override
  List<Object?> get props => [chatId, user];
}

class ChatListError extends ChatListState {
  final String message;

  const ChatListError(this.message);

  @override
  List<Object?> get props => [message];
}
