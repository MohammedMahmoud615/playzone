
import '../entities/football_stages_progress_entity.dart';

abstract class FootballStagesRepository {
  Future<FootballStagesProgressEntity> loadProgress(String userId);
}
