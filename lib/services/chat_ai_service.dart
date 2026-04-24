

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/message_model.dart';

class ChatAIService {
final String apiKey = dotenv.env['OPENROUTER_API_KEY'] ?? "Key not Found";
final Dio _dio= Dio(
  BaseOptions(
    baseUrl: "https://openrouter.ai/api/v1/",
        headers: {
      'Content-Type': 'application/json',
      'HTTP-Referer': 'https://yourapp.com',
  'X-Title': 'Your Chat App',
  },
      receiveTimeout: const Duration(seconds: 60),
  connectTimeout: const Duration(seconds: 30),
  )

);


Future<List<Message>> loadAllUserMessages(
    String currentUserId,
    ) async{
  final chatSnapshot = await FirebaseFirestore.instance.collection('chats').get();

  List<Message> allMessages =[];

  for(final chatDoc in chatSnapshot.docs){
    final messagesSnapshot = await FirebaseFirestore.instance.collection('chats')
        .doc(chatDoc.id)
        .collection('messages')
        .where('senderId', isEqualTo: currentUserId)
        .orderBy("timestamp", descending: true)
        .limit(20)
        .get();

    allMessages.addAll(
      messagesSnapshot.docs.map(
          (doc)=> Message.fromJson(doc.data()),
      ),
    );

  }
  allMessages.sort(
      (a,b)=> b.timestamp.compareTo(a.timestamp)
  );
  return allMessages.take(100).toList();
}
Future<String> generateReply({
  required String currentUserId,
  required List<Message> currentChatMessages,
  required Message latestMessage,
}) async{
  final  allUserMessages = await loadAllUserMessages(currentUserId);

  final styleExamples = allUserMessages
      .map((m) => m.text.trim())
      .where((text) => text.isNotEmpty)
      .take(100)
      .join('\n');

  final recentConversation= currentChatMessages.take(20)
  .map((m)=>{
    "role" : m.senderId == currentUserId ? "assistant" : "user",
    "content" : m.text,
  }
  ).toList();
try{
  final response = await _dio.post(
    "chat/completions",
    options: Options(
      headers: {
        "Authorization": 'Bearer $apiKey'
      },
    ),
    data: {
      "model" : "openai/gpt-oss-120b:free",
      "messages":[
        {
          "role":"system",
          "content":"""
          You are pretending to be the current user.

These are examples of how the current user writes across all chats:
$styleExamples

Rules:
- Copy the user's exact style, tone, slang, emoji use and sentence size.
- If the latest message is in English, reply in English.
- If the latest message is in Urdu, reply only in Roman Urdu.
- Never use Urdu letters.
- Never say you are AI.
- Generate exactly one short reply.
"""

        },
        ...recentConversation,
        {
          "role": "user",
          "content": latestMessage.text,

        }
      ]
    }
  );

  return response.data['choices'][0]['message']['content'].toString().trim();
} on DioException catch (e) {
throw Exception(
e.response?.data.toString() ?? e.message,
);
}
}

}
