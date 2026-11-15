import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/core/network/network_info.dart';
import 'package:playzone/features/auth/data/data_sources/login_data_source.dart';
import 'package:playzone/features/auth/data/models/login_model.dart';
import 'package:playzone/features/auth/data/models/register_model.dart';
import 'package:playzone/features/auth/domain/entities/login_entity.dart';
import 'package:playzone/features/auth/domain/entities/register_entuty.dart';
import 'package:playzone/features/auth/domain/repositories/login_reopsitory.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class LoginRepositoryImpl extends LoginRepository {
  final LoginDataSource loginDataSource;
  final NetworkInfo networkInfo;

  LoginRepositoryImpl({
    required this.loginDataSource,
    required this.networkInfo,
  });



@override
Future<Either<Failuer, Unit>> login(LoginEntity entity) async {
  final bool isConnected = await networkInfo.isConnected;

  if (!isConnected) {
    return const Left(OfflineFailuer());
  }

  try {
    final result = await loginDataSource.login(
      LoginModel(
        email: entity.email,
        password: entity.password,
      ),
    );

    return Right(result);
      } on AuthException {
      return Left(
        ServerFailuer('كلمة المرور خطأ أو أن الحساب غير موجود'),
      );
    } catch (e) {
      final error = e.toString();

      if (error.contains('ACCOUNT_DELETION_PENDING')) {
        return Left(
          ServerFailuer(
            'حسابك في انتظار الحذف، يرجى التواصل مع الدعم الفني.',
          ),
        );
      }

      if (error.contains('تعذر التحقق من حالة الحساب')) {
        return Left(
          ServerFailuer(
            'تعذر التحقق من حالة حسابك، حاول مرة أخرى.',
          ),
        );
      }

      return Left(
        ServerFailuer('حدث خطأ أثناء تسجيل الدخول'),
      );
    }
}

@override
Future<Either<Failuer, Unit>> addRegiste(
  RegisterEntity registerEntity,
) async {
  final bool isConnected = await networkInfo.isConnected;

  if (!isConnected) {
    return const Left(OfflineFailuer());
  }

  try {
    final result = await loginDataSource.addRegiste(
      RegisterModel(
        fullName: registerEntity.fullName,
        email: registerEntity.email,
        phone: registerEntity.phone,
        password: registerEntity.password,
        confirmPassword: registerEntity.confirmPassword,
        role: registerEntity.role,
      ),
    );

    return Right(result);
  } on AuthException catch (e) {
    String message = e.message;

    if (e.message.contains('For security purposes')) {
      final match = RegExp(
        r'after (\d+) seconds?',
      ).firstMatch(e.message);

      final seconds = int.tryParse(match?.group(1) ?? '') ?? 0;

      message = seconds > 0
          ? 'يرجى الانتظار $seconds ثانية قبل المحاولة مرة أخرى'
          : 'يمكنك المحاولة مرة أخرى الآن';
    }

    return Left(ServerFailuer(message));
  } catch (e) {
    return Left(ServerFailuer('حدث خطأ أثناء إنشاء الحساب'));
  }
}

  @override
  Future<Either<Failuer, Unit>> verifyCode({
    required String email,
    required String token,
  }) async {
    if (!await networkInfo.isConnected) {
      return Left(OfflineFailuer());
    }

    try {
      final result = await loginDataSource.verifyCode(
        email: email,
        token: token,
      );

      return Right(result);
    } catch (e) {
      return Left(ServerFailuer(e.toString()));
    }
  }
}
