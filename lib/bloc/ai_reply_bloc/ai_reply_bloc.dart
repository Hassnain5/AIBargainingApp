import 'package:ai_bargaining_app/models/message_model.dart';
import 'package:ai_bargaining_app/services/chat_ai_service.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'ai_reply_event.dart';
part 'ai_reply_state.dart';

class AiReplyBloc extends Bloc<AiReplyEvent, AiReplyState> {
  final ChatAIService _service = ChatAIService();
  AiReplyBloc() : super(AiReplyInitial()) {

    on<GenerateReplyEvent>(_onGenerateReply);
  }
Future<void> _onGenerateReply(GenerateReplyEvent event , Emitter<AiReplyState> emit) async{

emit(AiReplyLoading());
try{
  final reply = _service.generateReply(currentUserId: event.currentUserId,
      currentChatMessages: event.currentChatMessages,
      latestMessage: event.latestMessage);
  emit(AiReplyLoaded(reply: reply.toString()));
}
 catch (e) {
  emit(AIReplyError(e.toString()));
  }

}

}
