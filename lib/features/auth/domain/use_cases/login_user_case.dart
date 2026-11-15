import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/auth/domain/entities/login_entity.dart';
import 'package:playzone/features/auth/domain/repositories/login_reopsitory.dart';

class LoginUserCase {
  final LoginRepository loginReopsitory;

  LoginUserCase({required this.loginReopsitory});
  Future<Either<Failuer, Unit>> login(LoginEntity entity) async {
    return await loginReopsitory.login(entity);
  }
}
