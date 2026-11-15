import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/domain/repositories/field_repository.dart';

class GetAllFieldUseCase {
  final FieldRepository fieldRepository;

  GetAllFieldUseCase({required this.fieldRepository});

  Future<Either<Failuer, List<FieldEntity>>> call() async {
    return await fieldRepository.getAllField();
  }
}
