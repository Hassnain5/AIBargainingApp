import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:uuid/uuid.dart';

import '../bloc/chat_bloc/chat_bloc.dart';
import '../bloc/ai_reply_bloc/ai_reply_bloc.dart';
import '../models/user_model.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final UserModel otherUser;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final String _currentUserId;
  String? _lastAiProcessedMessageId;
  final InMemoryChatController _chatController = InMemoryChatController();

  bool isAiChatEnabled = false;

  @override
  void initState() {
    super.initState();
    _currentUserId = context.read<ChatBloc>().currentUserId;
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _handleMessageSend(String text) {
    if (text.trim().isEmpty) return;

    context.read<ChatBloc>().add(
      SendMessageEvent(
        chatId: widget.chatId,
        text: text.trim(),
        senderId: _currentUserId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.blue.shade100,
              backgroundImage: widget.otherUser.photoURL != null &&
                  widget.otherUser.photoURL!.isNotEmpty
                  ? NetworkImage(widget.otherUser.photoURL!)
                  : null,
              child: widget.otherUser.photoURL == null ||
                  widget.otherUser.photoURL!.isEmpty
                  ? Text(
                widget.otherUser.username.isNotEmpty
                    ? widget.otherUser.username[0].toUpperCase()
                    : '?',
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.otherUser.username,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            /// 🔥 AI Toggle Button
            IconButton(
              icon: Icon(
                isAiChatEnabled
                    ? Icons.smart_toy
                    : Icons.smart_toy_outlined,
                color: isAiChatEnabled ? Colors.green : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  isAiChatEnabled = !isAiChatEnabled;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isAiChatEnabled
                          ? 'AI chat started'
                          : 'AI chat stopped',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      /// 🔥 MULTI LISTENER (Chat + AI)
      body: MultiBlocListener(
        listeners: [
          /// 🔹 Listen Chat Messages
          BlocListener<ChatBloc, ChatState>(
            listener: (context, state) {
              if (state is ChatLoaded) {
                final messages = state.messages
                    .map(
                      (m) => TextMessage(
                    id: m.id,
                    authorId: m.senderId,
                    createdAt: m.timestamp.toUtc(),
                    text: m.text,
                  ),
                )
                    .toList();

                _chatController.setMessages(messages);

                ///  Trigger AI here
                if (isAiChatEnabled && messages.isNotEmpty) {
                  final latest = state.messages.last;

                  final isIncoming = latest.senderId != _currentUserId;

                  if (isIncoming && latest.id != _lastAiProcessedMessageId) {
                    _lastAiProcessedMessageId = latest.id;

                    context.read<AiReplyBloc>().add(
                      GenerateReplyEvent(
                        currentUserId: _currentUserId,
                        currentChatMessages: state.messages,
                        latestMessage: latest,
                      ),
                    );
                  }
                }
              }
            },
          ),

          /// 🔹 Listen AI Reply
          BlocListener<AiReplyBloc, AiReplyState>(
            listener: (context, state) {
              if (state is AiReplyLoaded) {
                context.read<ChatBloc>().add(
                  SendMessageEvent(
                    chatId: widget.chatId,
                    text: state.reply,
                    senderId: _currentUserId,
                  ),
                );
              }

              if (state is AIReplyError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],

        child: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            if (state is ChatLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ChatError) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            return Chat(
              chatController: _chatController,
              currentUserId: _currentUserId,
              onMessageSend: _handleMessageSend,
              resolveUser: (UserID id) async {
                if (id == _currentUserId) {
                  return const User(
                    id: 'me',
                    name: 'You',
                  );
                }

                return User(
                  id: widget.otherUser.id,
                  name: widget.otherUser.username,
                  imageSource: widget.otherUser.photoURL,
                );
              },
            );
          },
        ),
      ),
    );
  }
}