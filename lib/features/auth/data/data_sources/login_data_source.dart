import 'package:dartz/dartz.dart';
import 'package:playzone/features/auth/data/models/login_model.dart';
import 'package:playzone/features/auth/data/models/register_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class LoginDataSource {
  Future<Unit> login(LoginModel entity);

  Future<Unit> addRegiste(RegisterModel registerModel);

  Future<Unit> verifyCode({
    required String email,
    required String token,
  });
}

class LoginDataSourceImpl implements LoginDataSource {
  final SupabaseClient supabase;

  LoginDataSourceImpl({
    required this.supabase,
  });
  
@override
Future<Unit> login(LoginModel entity) async {
  try {
    final response = await supabase.auth.signInWithPassword(
      email: entity.email,
      password: entity.password,
    );

    if (response.user == null) {
      throw Exception('تعذر تسجيل الدخول');
    }

    return unit;
  } on AuthException catch (e) {
    final message = e.message.toLowerCase();

    // حساب محظور بسبب طلب حذف معلّق
    if (message.contains('banned')) {
      throw Exception('ACCOUNT_DELETION_PENDING');
    }

    rethrow;
  }
}

  @override
  Future<Unit> addRegiste(RegisterModel registerModel) async {
    try {
      final response = await supabase.auth.signUp(
        email: registerModel.email,
        password: registerModel.password,
        data: {
          'full_name': registerModel.fullName,
          'phone': registerModel.phone,
          'role': registerModel.role,
        },
      );

      // في بعض إعدادات Supabase:
      // إذا كان البريد موجودًا مسبقًا قد لا يظهر كـ AuthException،
      // وإنما يرجع User بدون identities.
      final user = response.user;

      if (user != null &&
          user.identities != null &&
          user.identities!.isEmpty) {
        throw const AuthException(
          'هذا البريد الإلكتروني مسجل بالفعل',
        );
      }

      return unit;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();

      if (message.contains('already registered') ||
          message.contains('already exists') ||
          message.contains('user already registered')) {
        throw const AuthException(
          'هذا البريد الإلكتروني مسجل بالفعل',
        );
      }

      rethrow;
    }
  }

  @override
  Future<Unit> verifyCode({
    required String email,
    required String token,
  }) async {
    await supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );

    return unit;
  }
}