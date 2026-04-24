part of 'ai_reply_bloc.dart';

abstract class AiReplyState extends Equatable {
  const AiReplyState();
  @override
  List<Object?> get props => [];
}

final class AiReplyInitial extends AiReplyState {

}
final class AiReplyLoading extends AiReplyState{}

final class AiReplyLoaded extends AiReplyState{
  final String reply;

  const AiReplyLoaded({required this.reply});

  @override
  List<Object?> get props => [reply];
}
class AIReplyError extends AiReplyState {
  final String message;

  const AIReplyError(this.message);

  @override
  List<Object?> get props => [message];
}