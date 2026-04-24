part of 'ai_reply_bloc.dart';

abstract class AiReplyEvent extends Equatable {
  const AiReplyEvent();

  @override
  List<Object?> get props => [];


}

class GenerateReplyEvent extends AiReplyEvent{
  final String currentUserId;
  final List<Message> currentChatMessages;
  final Message latestMessage;

  const GenerateReplyEvent({
    required this.currentUserId,
    required this.currentChatMessages,
    required this.latestMessage,
  });

  @override
  List<Object?> get props => [
    currentUserId,
    currentChatMessages,
    latestMessage,
  ];



}
