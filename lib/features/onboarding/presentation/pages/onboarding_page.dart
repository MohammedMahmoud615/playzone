import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/onboarding/data/data_sources/onboarding_local_data_source.dart';
import 'package:playzone/features/onboarding/presentation/widgets/cubit/onboarding_cubit.dart';
import 'package:playzone/features/onboarding/presentation/widgets/cubit/onboarding_state.dart';

import '../widgets/onboarding_content.dart';
import '../widgets/onboarding_indicator.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onFinished;

  const OnboardingPage({super.key, required this.onFinished});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final PageController _pageController;

  final List<Map<String, String>> pages = [
    {
      'image': 'assets/images/Football_Goal-bro.svg',
      'title': 'مرحباً بك في كلاسبكو',
      'description': 'اكتشف أفضل الملاعب واحجز ملعبك بسهولة',
    },
    {
      'image': 'assets/images/Missed_chances-bro.svg',
      'title': 'اختر ملعبك ووقتك',
      'description': 'استعرض الملاعب واختر الوقت المناسب لك',
    },
    {
      'image': 'assets/images/Soccer-bro.svg',
      'title': 'ابدأ متعة كرة القدم',
      'description': 'احجز الآن واستمتع بتجربة رياضية مميزة',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _nextPage(BuildContext context, OnboardingState state) async {
    if (state.currentPage < pages.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      await context.read<OnboardingCubit>().completeOnboarding();

      if (!context.mounted) return;

      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(dataSource: OnboardingLocalDataSource()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SafeArea(
                child: BlocBuilder<OnboardingCubit, OnboardingState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: pages.length,
                            onPageChanged: (index) {
                              context.read<OnboardingCubit>().changePage(index);
                            },
                            itemBuilder: (context, index) {
                              final page = pages[index];

                              return OnboardingContent(
                                image: page['image']!,
                                title: page['title']!,
                                description: page['description']!,
                              );
                            },
                          ),
                        ),

                        OnboardingIndicator(
                          currentPage: state.currentPage,
                          pageCount: pages.length,
                        ),

                        const SizedBox(height: 35),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: () => _nextPage(context, state),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00E676),
                                foregroundColor: const Color(0xFF0A1128),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                state.currentPage == pages.length - 1
                                    ? 'ابدأ الآن'
                                    : 'التالي',
                                          style:Theme.of(context).textTheme.titleLarge

                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
