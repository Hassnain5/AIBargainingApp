import 'package:cloud_firestore/cloud_firestore.dart';

class RecentChat {
  final String chatId;
  final String otherUserId;
  final String username;
  final String? photoURL;
  final String lastMessage;
  final DateTime timestamp;

  RecentChat({
    required this.chatId,
    required this.otherUserId,
    required this.username,
    this.photoURL,
    required this.lastMessage,
    required this.timestamp,
  });

  factory RecentChat.fromJson(Map<String, dynamic> json) {
    return RecentChat(
      chatId: json['chatId'] ?? '',
      otherUserId: json['otherUserId'] ?? '',
      username: json['username'] ?? '',
      photoURL: json['photoURL'],
      lastMessage: json['text'] ?? '',
      timestamp: (json['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}