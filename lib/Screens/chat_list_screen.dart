import 'dart:async';

import 'package:ai_bargaining_app/Screens/log_in_screen.dart';
import 'package:ai_bargaining_app/bloc/log_out_bloc/log_out_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/chat_bloc/chat_bloc.dart';
import '../bloc/chat_list_bloc/chat_list_bloc.dart';
import '../models/recent_chats_model.dart';
import '../models/user_model.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final String currentUserId;

  const ChatListScreen({
    super.key,
    required this.currentUserId,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<ChatListBloc>().add( LoadRecentChats(widget.currentUserId));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (value.trim().isEmpty) {
        context.read<ChatListBloc>().add(LoadRecentChats(widget.currentUserId));
      } else {
        context.read<ChatListBloc>().add(SearchUsers(value.trim(),widget.currentUserId));
      }
    });
  }

  String _buildChatId(String currentUserId, String otherUserId) {
    final ids = [currentUserId, otherUserId]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  void _openChat(UserModel user) {
    final chatId = _buildChatId(widget.currentUserId, user.id);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => ChatBloc(
            chatId: chatId,
            currentUserId: widget.currentUserId,
          ),
          child: ChatScreen(
            chatId: chatId,
            otherUser: user,
          ),
        ),
      ),
    );
  }
  String _formatTime(DateTime time) {
    final now = DateTime.now();

    if (now.year == time.year &&
        now.month == time.month &&
        now.day == time.day) {
      final hour = time.hour > 12 ? time.hour - 12 : time.hour;
      final displayHour = hour == 0 ? 12 : hour;
      final period = time.hour >= 12 ? 'PM' : 'AM';

      return '$displayHour:${time.minute.toString().padLeft(2, '0')} $period';
    }

    return '${time.day}/${time.month}/${time.year}';
  }

  Widget _buildAvatar({
    required String username,
    String? photoURL,
  }) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.blue.shade100,
      backgroundImage:
      photoURL != null && photoURL.isNotEmpty ? NetworkImage(photoURL) : null,
      child: (photoURL == null || photoURL.isEmpty)
          ? Text(
        username.isNotEmpty ? username[0].toUpperCase() : '?',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF4F5F7),
        appBar: AppBar(
          actions: [
            BlocConsumer<LogOutBloc, LogOutState>(
              listener: (context, state) async {
                if (state is LogOutSuccessfull) {
                  Navigator.of(context).pop(); // close loading dialog

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                        (route) => false,
                  );
                }

                if (state is LogOutFailed) {
                  Navigator.of(context).pop(); // close loading dialog

                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        title: Row(
                          children: const [
                            Icon(
                              Icons.error_outline_rounded,
                              color: Colors.red,
                              size: 28,
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Logout Failed",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        content: Text(
                          state.message,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        actions: [
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text("OK"),
                          ),
                        ],
                      );
                    },
                  );
                }

                if (state is LogOutLoading) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 24,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(strokeWidth: 2.8),
                              ),
                              SizedBox(width: 18),
                              Text(
                                "Signing out...",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              },
              builder: (context, state) {
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    tooltip: "Logout",
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.red,
                      size: 22,
                    ),
                    onPressed: state is LogOutLoading
                        ? null
                        : () async {
                      final shouldLogout = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            titlePadding:
                            const EdgeInsets.fromLTRB(24, 24, 24, 12),
                            contentPadding:
                            const EdgeInsets.fromLTRB(24, 0, 24, 12),
                            actionsPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            title: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.logout_rounded,
                                    color: Colors.red,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Text(
                                    "Confirm Logout",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            content: Text(
                              "Are you sure you want to log out from your account?",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade700,
                                height: 1.45,
                              ),
                            ),
                            actions: [
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.pop(dialogContext, false);
                                },
                                child: const Text("Cancel"),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.pop(dialogContext, true);
                                },
                                child: const Text("Logout"),
                              ),
                            ],
                          );
                        },
                      );

                      if (shouldLogout == true) {
                        context.read<LogOutBloc>().add(LogOut());
                      }
                    },
                  ),
                );
              },
            ),
          ],
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: const Text(
            'Chats',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ChatListBloc, ChatListState>(
                builder: (context, state) {
                  if (state is ChatListLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is ChatListError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          state.message,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (state is ChatListLoaded) {
                    if (state.users.isEmpty) {
                      return const Center(
                        child: Text(
                          'No users found',
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: state.users.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 84,
                        color: Colors.grey.shade300,
                      ),
                      itemBuilder: (context, index) {
                        final user = state.users[index];

                        return ListTile(
                          onTap: () => _openChat(user),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          leading: _buildAvatar(
                            username: user.username,
                            photoURL: user.photoURL,
                          ),
                          title: Text(
                            user.username,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }

                  if (state is RecentChatsLoaded) {
                    if (state.chats.isEmpty) {
                      return const Center(
                        child: Text(
                          'No recent chats',
                          style: TextStyle(fontSize: 16),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: state.chats.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 84,
                        color: Colors.grey.shade300,
                      ),
                      itemBuilder: (context, index) {
                        final RecentChat chat = state.chats[index];

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: _buildAvatar(
                            username: chat.username,
                            photoURL: chat.photoURL,
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  chat.username,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatTime(chat.timestamp),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              chat.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          onTap: () {
                            final user = UserModel(
                              id: chat.otherUserId,
                              username: chat.username,
                              email: '',
                              photoURL: chat.photoURL,
                              lastSeen: DateTime.now(),
                            );

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider(
                                  create: (_) => ChatBloc(
                                    chatId: chat.chatId,
                                    currentUserId: widget.currentUserId,
                                  )..add(LoadMessagesEvent(chatId: chat.chatId)),
                                  child: ChatScreen(
                                    chatId: chat.chatId,
                                    otherUser: user,
                                  ),
                                )
                              ),
                            );
                          },
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      );
  }
}