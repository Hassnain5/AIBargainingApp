part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];

}

class LoadMessagesEvent extends ChatEvent{
  final String chatId;

  const LoadMessagesEvent({required this.chatId});

  List<Object?> get props => [chatId];

}

class SendMessageEvent extends ChatEvent{
  final String chatId;
  final String text;
  final String senderId;


  const SendMessageEvent({required this.chatId, required this.text, required this.senderId});

  List<Object?> get props => [text, senderId];

}

class DeleteMessageEvent extends ChatEvent{
  final String messageId;

  const DeleteMessageEvent({required this.messageId});

  List<Object?> get props => [messageId];
}

class ClearChatEvent extends ChatEvent {}


