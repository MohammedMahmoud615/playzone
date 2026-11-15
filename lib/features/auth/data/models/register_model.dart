import 'package:playzone/features/auth/domain/entities/register_entuty.dart';

class RegisterModel extends RegisterEntity {
  const RegisterModel({
    required super.fullName,
    required super.email,
    required super.phone,
    required super.password,
    required super.confirmPassword,
    required super.role,
  });
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'confirmPassword': confirmPassword,
      'role': role,
    };
  }
}
