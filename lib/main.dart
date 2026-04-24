import 'package:ai_bargaining_app/Screens/log_in_screen.dart';
import 'package:ai_bargaining_app/bloc/ai_reply_bloc/ai_reply_bloc.dart';
import 'package:ai_bargaining_app/bloc/chat_list_bloc/chat_list_bloc.dart';
import 'package:ai_bargaining_app/bloc/log_in_bloc/log_in_bloc.dart';
import 'package:ai_bargaining_app/bloc/log_out_bloc/log_out_bloc.dart';
import 'package:ai_bargaining_app/bloc/sign_up_bloc/sign_up_bloc.dart';
import 'package:ai_bargaining_app/firebase_options.dart';
import 'package:ai_bargaining_app/screens/chat_list_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LogInBloc>(
          create: (_) => LogInBloc(),
        ),
        BlocProvider<LogOutBloc>(
          create: (_) => LogOutBloc(),
        ),
        BlocProvider<SignUpBloc>(
          create: (_) => SignUpBloc(),
        ),
        BlocProvider<ChatListBloc>(
          create: (_) => ChatListBloc(),
        ),
        BlocProvider<AiReplyBloc>(
          create: (_) => AiReplyBloc(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Chat App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
          ),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Firebase is still checking if a user is already logged in
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is logged in
        if (snapshot.hasData && snapshot.data != null) {
          final currentUser = snapshot.data!;

          return ChatListScreen(
            currentUserId: currentUser.uid,
          );
        }

        // No user logged in
        return const LoginScreen();
      },
    );
  }
}