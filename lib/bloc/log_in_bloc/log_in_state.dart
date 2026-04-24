part of 'log_in_bloc.dart';

abstract class LogInState extends Equatable {
  const LogInState();
  @override
  List<Object?> get props => [];
}

class LogInInitial extends LogInState {}
class LogInLoading extends LogInState{}
class LogInSuccess extends LogInState{
  final String userId;

  const LogInSuccess({required this.userId});

  @override
  List<Object?> get props => [userId];
}
class LogInFaliure extends LogInState{
  final String message;
  const LogInFaliure(this.message);

  @override
  List<Object?> get props => [message];
}

