import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/domain/repositories/field_repository.dart';

class GetFieldByIdUseCase {
  final FieldRepository fieldRepository;

  GetFieldByIdUseCase({required this.fieldRepository});
  Future<Either<Failuer, FieldEntity>> call(int id) async {
    return await fieldRepository.getFieldById(id);
  }
}
