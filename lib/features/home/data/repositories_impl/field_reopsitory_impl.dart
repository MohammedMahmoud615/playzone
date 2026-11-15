import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/core/network/network_info.dart';
import 'package:playzone/features/home/data/data_sources/field_data_source.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/domain/repositories/field_repository.dart';

class FieldRepositoryImpl extends FieldRepository {
  final FieldDataSource fieldDataSource;
  final NetworkInfo networkInfo;

  FieldRepositoryImpl({
    required this.fieldDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failuer, List<FieldEntity>>> getAllField() async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      final result = await fieldDataSource.getAllField();
      return Right(result);
    } catch (e) {
      return Left(
        ServerFailuer(e.toString()),
      );
    }
  }

  @override
  Future<Either<Failuer, FieldEntity>> getFieldById(int id) async{
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      final result = await fieldDataSource.getFieldById(id);
      return Right(result);
    } catch (e) {
      return Left(
        ServerFailuer(e.toString()),
      );
    }
  }
}