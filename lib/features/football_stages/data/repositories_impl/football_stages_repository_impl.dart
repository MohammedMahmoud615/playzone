
import 'package:playzone/features/football_stages/data/data_sources/football_stages_remote_data_source.dart';

import '../../domain/entities/football_stages_progress_entity.dart';
import '../../domain/repositories/football_stages_repository.dart';

class FootballStagesRepositoryImpl implements FootballStagesRepository {
  final FootballStagesRemoteDataSource remoteDataSource;

  FootballStagesRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<FootballStagesProgressEntity> loadProgress(
    String userId,
  ) async {
    return await remoteDataSource.loadProgress(userId);
  }
}
