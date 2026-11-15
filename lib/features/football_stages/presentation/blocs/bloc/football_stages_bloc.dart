
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/football_stages/domain/use_cases/get_football_stages_progress_usecase.dart';

import 'football_stages_event.dart';
import 'football_stages_state.dart';

class FootballStagesBloc
    extends Bloc<FootballStagesEvent, FootballStagesState> {
  final GetFootballStagesProgressUseCase getProgressUseCase;

  String? _userId;

  FootballStagesBloc({
    required this.getProgressUseCase,
  }) : super(FootballStagesInitial()) {
    on<LoadFootballStagesProgress>(_onLoadProgress);
    on<RefreshFootballStagesProgress>(_onRefreshProgress);
  }

  Future<void> _onLoadProgress(
    LoadFootballStagesProgress event,
    Emitter<FootballStagesState> emit,
  ) async {
    _userId = event.userId;

    await _loadProgress(emit);
  }

  Future<void> _onRefreshProgress(
    RefreshFootballStagesProgress event,
    Emitter<FootballStagesState> emit,
  ) async {
    await _loadProgress(emit);
  }

  Future<void> _loadProgress(
    Emitter<FootballStagesState> emit,
  ) async {
    if (_userId == null) {
      emit(FootballStagesUnauthenticated());
      return;
    }

    emit(FootballStagesLoading());

    try {
      final progress = await getProgressUseCase(_userId!);

      emit(FootballStagesLoaded(progress));
    } catch (e) {
      emit(
        FootballStagesError(
          'تعذر تحميل تقدمك. تحقق من الإنترنت ثم حاول مجددًا.',
        ),
      );
    }
  }
}
