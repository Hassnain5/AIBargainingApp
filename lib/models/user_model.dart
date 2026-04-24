import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String username;
  final String email;
  final String? photoURL;
  final DateTime lastSeen;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.photoURL,
    required this.lastSeen,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) => UserModel(
    id: id,
    username: data['username'] ?? '',
    email: data['email'] ?? '',
    photoURL: data['photoURL'],
    lastSeen: (data['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'photoURL': photoURL,
    'lastSeen': Timestamp.fromDate(lastSeen),
  };
}