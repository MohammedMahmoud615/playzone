part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

// =========================
// Login
// =========================

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

final class LoginLoaded extends LoginState {}

final class LoginNoInternet extends LoginState {}

final class LoginError extends LoginState {
  final String message;

  const LoginError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}

// =========================
// Register
// =========================

final class RegisterLoading extends LoginState {}

final class RegisterLoaded extends LoginState {}

final class RegisterNoInternet extends LoginState {}

final class RegisterError extends LoginState {
  final String message;

  const RegisterError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}

// =========================
// Verify Code
// =========================

final class VerifyCodeLoading extends LoginState {}

final class VerifyCodeLoaded extends LoginState {}

final class VerifyCodeNoInternet extends LoginState {}

final class VerifyCodeError extends LoginState {
  final String message;

  const VerifyCodeError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}