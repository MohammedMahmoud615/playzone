part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object> get props => [];
}

final class LoginSubmitted extends LoginEvent {
  final LoginEntity login;

  const LoginSubmitted({required this.login});

  @override
  List<Object> get props => [login];
}

final class Register extends LoginEvent {
  final RegisterEntity register;

  const Register({required this.register});

  @override
  List<Object> get props => [register];
}
final class VerifyCode extends LoginEvent {
  final String email;
  final String token;

  const VerifyCode({
    required this.email,
    required this.token,
  });

  @override
  List<Object> get props => [email, token];
}
