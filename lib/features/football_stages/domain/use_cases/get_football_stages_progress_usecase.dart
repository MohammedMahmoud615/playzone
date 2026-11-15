
import '../entities/football_stages_progress_entity.dart';
import '../repositories/football_stages_repository.dart';

class GetFootballStagesProgressUseCase {
  final FootballStagesRepository repository;

  GetFootballStagesProgressUseCase(this.repository);

  Future<FootballStagesProgressEntity> call(String userId) {
    return repository.loadProgress(userId);
  }
}
