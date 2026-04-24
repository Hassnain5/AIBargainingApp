import 'package:equatable/equatable.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart'; // v2: models live here
import 'package:uuid/uuid.dart';

class Message extends Equatable {
  final String id;
  final String text;
  final String senderId;
  final DateTime timestamp;

  Message({
    String? id,
    required this.text,
    required this.senderId,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  // v2: use authorId (String) instead of author (User), createdAt is DateTime
  TextMessage toTextMessage() => TextMessage(
    id: id,
    authorId: senderId,       // v2: authorId replaces author: types.User(...)
    createdAt: timestamp.toUtc(),
    text: text,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'senderId': senderId,
    'timestamp': timestamp.toIso8601String(),
  };

  static Message fromJson(Map<String, dynamic> json) => Message(
    id: json['id'] as String,
    text: json['text'] as String,
    senderId: json['senderId'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );

  @override
  List<Object?> get props => [id, text, senderId, timestamp];
}