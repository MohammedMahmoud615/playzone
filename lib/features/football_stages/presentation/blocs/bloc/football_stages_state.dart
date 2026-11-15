
import 'package:playzone/features/football_stages/domain/entities/football_stages_progress_entity.dart';


abstract class FootballStagesState {}

class FootballStagesInitial extends FootballStagesState {}

class FootballStagesLoading extends FootballStagesState {}

class FootballStagesUnauthenticated extends FootballStagesState {}

class FootballStagesLoaded extends FootballStagesState {
  final FootballStagesProgressEntity progress;

  FootballStagesLoaded(this.progress);
}

class FootballStagesError extends FootballStagesState {
  final String message;

  FootballStagesError(this.message);
}
