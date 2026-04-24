import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'log_in_event.dart';
part 'log_in_state.dart';

class LogInBloc extends Bloc<LogInEvent, LogInState> {
  final FirebaseAuth _auth =FirebaseAuth.instance;

  LogInBloc() : super(LogInInitial()) {
    on<LogInEvent>((event, emit) {

    });
    on<LoginWithEmailEvent>(_onLogInWithEmail);
  }
  Future<void> _onLogInWithEmail(LoginWithEmailEvent event , Emitter<LogInState> emit) async{

    emit(LogInLoading());
    try{
      await _auth.signInWithEmailAndPassword(
          email: event.email,
          password: event.password
      );
      emit(LogInSuccess( userId: _auth.currentUser!.uid.toString()));

    } on FirebaseAuthException catch (e){
      emit(LogInFaliure("$e"));
    }

  }
}
