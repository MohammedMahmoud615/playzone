import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/auth/domain/entities/login_entity.dart';
import 'package:playzone/features/auth/domain/entities/register_entuty.dart';

abstract class LoginRepository {
 Future<Either<Failuer, Unit>> login(LoginEntity entity);
 Future<Either<Failuer, Unit>> addRegiste(RegisterEntity registerEntity);
  Future<Either<Failuer, Unit>> verifyCode({
    required String email,
    required String token,
  });
}