import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';

abstract class FieldRepository {
  Future<Either<Failuer,List<FieldEntity>>>getAllField();
    Future<Either<Failuer,FieldEntity>>getFieldById(int id);

}