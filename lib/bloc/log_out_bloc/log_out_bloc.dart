import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'log_out_event.dart';
part 'log_out_state.dart';

class LogOutBloc extends Bloc<LogOutEvent, LogOutState> {
  final FirebaseAuth _auth =FirebaseAuth.instance;
  LogOutBloc() : super(LogOutInitial()) {

on<LogOut>(_logOut);
  }
  Future<void> _logOut (LogOut event, Emitter<LogOutState> emit) async{
    emit(LogOutLoading());
    try{

      await _auth.signOut();
      emit(LogOutSuccessfull());


    } on FirebaseAuthException catch (e){
      emit(LogOutFailed(message: "Auth Exception $e"));
    } catch (e){
      emit(LogOutFailed(message: e.toString()));
    }
  }
}
