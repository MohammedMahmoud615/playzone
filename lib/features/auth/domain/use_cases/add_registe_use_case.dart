import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/auth/domain/entities/register_entuty.dart';
import 'package:playzone/features/auth/domain/repositories/login_reopsitory.dart';

class AddRegisteUseCase {
  final LoginRepository loginRepository;

  AddRegisteUseCase({required this.loginRepository});
  Future<Either<Failuer, Unit>> call(RegisterEntity registerEntity) async {
    return await loginRepository.addRegiste(registerEntity);
  }
}
