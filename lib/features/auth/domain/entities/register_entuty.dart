import 'package:equatable/equatable.dart';

class RegisterEntity extends Equatable {
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;
  final String role;

  const RegisterEntity({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.confirmPassword,
    required this.role,
  });

  @override
  List<Object?> get props => [
    fullName,
    email,
    phone,
    password,
    confirmPassword,
    role,
  ];
}
