import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/onboarding/data/data_sources/onboarding_local_data_source.dart';

import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingLocalDataSource dataSource;

  OnboardingCubit({
    required this.dataSource,
  }) : super(const OnboardingState());

  void changePage(int index) {
    emit(state.copyWith(currentPage: index));
  }

  Future<void> completeOnboarding() async {
    await dataSource.completeOnboarding();
  }
}