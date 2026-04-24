import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  SignUpBloc() : super(SignUpInitial()) {
    on<SignUpWithEmailEvent>(_signupWithEmail);
  }

  Future<void> _signupWithEmail(
      SignUpWithEmailEvent event,
      Emitter<SignUpState> emit,
      ) async {
    emit(SignUpLoading());

    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );

      final user = userCredential.user;

      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'id': user.uid,
          'username': event.username,
          'email': event.email,
          'photoURL': '',
          'lastSeen': Timestamp.now(),
          'recentChats': [],
        });
      }

      emit(SignUpSuccess(userId: user!.uid));
    } catch (e) {
      emit(SignUpFailure(e.toString()));
    }
  }
}