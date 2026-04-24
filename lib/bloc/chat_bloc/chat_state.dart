part of 'chat_bloc.dart';

abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object> get props => [];
}

final class ChatInitial extends ChatState {}

final class ChatLoading extends ChatState{}

final class ChatLoaded extends ChatState{
  final List<Message> messages;

  const ChatLoaded({ required this.messages});
  @override
  List<Object> get props => [messages];
}
final class MessageSending extends ChatState{
  final List<Message> message;

  const MessageSending({required this.message});
  List<Object> get props => [message];

}

final class ChatError extends ChatState{
  final String message;

  const ChatError({required this.message});
  List<Object> get props => [message];

}

final class ChatCleared extends ChatState{}


