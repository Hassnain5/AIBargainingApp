part of 'log_out_bloc.dart';

sealed class LogOutState extends Equatable {
  const LogOutState();
  @override
  List<Object> get props => [];
}

final class LogOutInitial extends LogOutState {

}
final class LogOutLoading extends LogOutState{

}
final class LogOutSuccessfull extends LogOutState{}

final class LogOutFailed extends LogOutState{
  final String message;
  LogOutFailed({required this.message});

  @override
  List<Object> get props => [message];
}