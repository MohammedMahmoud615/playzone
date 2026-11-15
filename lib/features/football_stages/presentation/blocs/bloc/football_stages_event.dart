


abstract class FootballStagesEvent {}

class LoadFootballStagesProgress extends FootballStagesEvent {
  final String? userId;

  LoadFootballStagesProgress(this.userId);
}

// حدث تحديث بيانات المراحل
class RefreshFootballStagesProgress extends FootballStagesEvent {}

