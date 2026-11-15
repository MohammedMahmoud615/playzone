import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/auth/domain/repositories/login_reopsitory.dart';

class VerifycodeUseCase {
  final LoginRepository loginRepository;

  VerifycodeUseCase({required this.loginRepository});
  Future<Either<Failuer, Unit>> call({
    required String email,
    required String token,
  }) async {
    return await loginRepository.verifyCode(email: email, token: token);
  }
}
