
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_bloc.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_event.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_state.dart';


import '../widgets/football_pitch_painter.dart';
import '../widgets/football_progress_header.dart';
import '../widgets/football_stage_node.dart';

class FootballStagesPage extends StatefulWidget {
  const FootballStagesPage({super.key});

  @override
  State<FootballStagesPage> createState() => _FootballStagesPageState();
}

class _FootballStagesPageState extends State<FootballStagesPage>
    with TickerProviderStateMixin {
  static const Color gold = Color(0xFFFFB52E);

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  late final AnimationController _rewardController;
  late final Animation<double> _rewardScaleAnimation;

  late final AnimationController _celebrationController;

  int _previousAvailableRewardCount = 0;
  bool _hasLoadedInitialData = false;

  @override
  void initState() {
    super.initState();

    // حركة نبض المراحل الحالية.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(
      begin: 0.93,
      end: 1.08,
    ).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // حركة نبض المكافأة.
    _rewardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _rewardScaleAnimation = Tween<double>(
      begin: 0.96,
      end: 1.07,
    ).animate(
      CurvedAnimation(
        parent: _rewardController,
        curve: Curves.easeInOut,
      ),
    );

    // حركة الاحتفال عند الحصول على مكافأة.
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rewardController.dispose();
    _celebrationController.dispose();

    super.dispose();
  }

  // =========================================================
  // حساب بيانات المراحل
  // =========================================================

  bool _isRewardAvailable(int availableCount) {
    return availableCount > 0;
  }

  bool _isRewardRedeemed(int redeemedCount) {
    return redeemedCount > 0;
  }

  int _getCompletedBookings(int totalBookings) {
    return totalBookings % 10;
  }

  int _getCurrentStage(int totalBookings) {
    final completedBookings = _getCompletedBookings(totalBookings);

    if (totalBookings > 0 && completedBookings == 0) {
      return 11;
    }

    return completedBookings + 1;
  }

  double _getProgressValue(int completedBookings) {
    return completedBookings / 10.0;
  }

  String _getMotivationMessage({
    required int totalBookings,
    required int completedBookings,
    required int availableRewardCount,
    required bool rewardRedeemed,
  }) {
    if (availableRewardCount > 0) {
      return 'مبروك! لديك $availableRewardCount ساعة مجانية متاحة 🎁';
    }

    if (totalBookings > 0 && completedBookings == 0) {
      return rewardRedeemed
          ? 'استخدمت مكافأتك! أكمل حجوزات جديدة واربح ساعة أخرى ⚽'
          : 'أكملت عشرة حجوزات! تحقق من مكافأتك 🎁';
    }

    final remaining = 10 - completedBookings;

    if (remaining == 1) {
      return 'باقي حجز مكتمل واحد وتربح ساعة مجانية!';
    }

    return 'باقي $remaining حجوزات مكتملة لتحصل على ساعة مجانية';
  }

  // =========================================================
  // معالجة الحصول على مكافأة جديدة
  // =========================================================

  void _onProgressChanged(
    BuildContext context,
    FootballStagesState state,
  ) {
    if (state is! FootballStagesLoaded) return;

    final currentAvailableCount =
        state.progress.availableRewardCount;

    final rewardJustEarned = _hasLoadedInitialData &&
        currentAvailableCount > _previousAvailableRewardCount;

    _previousAvailableRewardCount = currentAvailableCount;
    _hasLoadedInitialData = true;

    if (rewardJustEarned) {
      _celebrationController.forward(from: 0);
    }
  }

  // =========================================================
  // واجهة التحميل
  // =========================================================

  Widget _buildLoading() {
    return Scaffold(
      body: Center(
        child: Lottie.asset(
          'assets/animations/Lodinge.json',
          width: 200,
          height: 200,
        ),
      ),
    );
  }

  // =========================================================
  // واجهة تسجيل الدخول
  // =========================================================

  Widget _buildUnauthenticated() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقدم'),
      ),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'سجّل الدخول حتى تشاهد تقدمك ومكافآتك.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // واجهة الخطأ
  // =========================================================

  Widget _buildError(BuildContext context, String message) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقدم'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.white70,
                  size: 45,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<FootballStagesBloc>().add(
                      RefreshFootballStagesProgress(),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // الصفحة الرئيسية للمراحل
  // =========================================================

  Widget _buildStagesContent({
    required BuildContext context,
    required int totalConfirmedBookings,
    required int availableRewardCount,
    required int redeemedRewardCount,
  }) {
    final rewardAvailable = _isRewardAvailable(
      availableRewardCount,
    );

    final rewardRedeemed = _isRewardRedeemed(
      redeemedRewardCount,
    );

    final completedBookings = _getCompletedBookings(
      totalConfirmedBookings,
    );

    final currentStage = _getCurrentStage(
      totalConfirmedBookings,
    );

    final progressValue = _getProgressValue(
      completedBookings,
    );

    final motivationMessage = _getMotivationMessage(
      totalBookings: totalConfirmedBookings,
      completedBookings: completedBookings,
      availableRewardCount: availableRewardCount,
      rewardRedeemed: rewardRedeemed,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('طريق البطولة'),
          actions: [
            IconButton(
              tooltip: 'تحديث التقدم',
              onPressed: () {
                context.read<FootballStagesBloc>().add(
                  RefreshFootballStagesProgress(),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AspectRatio(
                aspectRatio: 0.92,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;

                    final stageSize = width * 0.145;

                    const positions = <Offset>[
                      Offset(0.12, 0.40),
                      Offset(0.23, 0.22),
                      Offset(0.44, 0.20),
                      Offset(0.66, 0.20),
                      Offset(0.85, 0.28),
                      Offset(0.90, 0.45),
                      Offset(0.90, 0.63),
                      Offset(0.77, 0.77),
                      Offset(0.54, 0.80),
                      Offset(0.30, 0.80),
                      Offset(0.12, 0.63),
                    ];

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          // أرضية الملعب.
                          Positioned.fill(
                            child: CustomPaint(
                              painter: FootballPitchPainter(),
                            ),
                          ),

                          // عنوان طريق البطولة.
                          Positioned(
                            top: height * 0.280,
                            left: 0,
                            right: 0,
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.sports_soccer_rounded,
                                  color: Colors.white,
                                  size: 34,
                                ),
                                Text(
                                  'طريق البطولة',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black45,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'أكمل 10 حجوزات مكتملة واربح ساعة مجانية',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // شريط التقدم ورسالة التحفيز.
                          Positioned(
                            top: height * 0.52,
                            left: width * 0.16,
                            right: width * 0.16,
                            child: FootballProgressHeader(
                              motivationMessage: motivationMessage,
                              completedBookings: completedBookings,
                              progressValue: progressValue,
                              rewardAvailable: rewardAvailable,
                            ),
                          ),

                          // حركة الاحتفال عند الحصول على مكافأة.
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _celebrationController,
                                builder: (context, child) {
                                  final t = _celebrationController.value;

                                  if (t <= 0 || t >= 1) {
                                    return const SizedBox.shrink();
                                  }

                                  return Center(
                                    child: Opacity(
                                      opacity: (1 - t) * 0.9,
                                      child: Transform.scale(
                                        scale: 0.7 + (t * 1.3),
                                        child: Container(
                                          padding: const EdgeInsets.all(18),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF082653)
                                                .withValues(alpha: 0.94),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: gold,
                                              width: 3,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: gold.withValues(
                                                  alpha: 0.8,
                                                ),
                                                blurRadius: 35,
                                                spreadRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.workspace_premium_rounded,
                                            color: gold,
                                            size: 58,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // مراحل طريق البطولة.
                          for (int i = 0; i < positions.length; i++)
                            Positioned(
                              left: width * positions[i].dx -
                                  stageSize / 2,
                              top: height * positions[i].dy -
                                  stageSize / 2,
                              width: stageSize,
                              height: stageSize,
                              child: FootballStageNode(
                                number: i + 1,
                                isCompleted:
                                    i + 1 <= completedBookings &&
                                        i + 1 != 11,
                                isCurrent:
                                    i + 1 == currentStage &&
                                        i + 1 != 11,
                                isReward: i + 1 == 11,
                                rewardAvailable: rewardAvailable,
                                rewardRedeemed: rewardRedeemed,
                                pulseAnimation: _pulseAnimation,
                                rewardScaleAnimation:
                                    _rewardScaleAnimation,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // Build
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FootballStagesBloc, FootballStagesState>(
      listener: _onProgressChanged,
      builder: (context, state) {
        if (state is FootballStagesLoaded) {
          return _buildStagesContent(
            context: context,
            totalConfirmedBookings:
                state.progress.totalConfirmedBookings,
            availableRewardCount:
                state.progress.availableRewardCount,
            redeemedRewardCount:
                state.progress.redeemedRewardCount,
          );
        }

        if (state is FootballStagesUnauthenticated) {
          return _buildUnauthenticated();
        }

        if (state is FootballStagesError) {
          return _buildError(context, state.message);
        }

        return _buildLoading();
      },
    );
  }
}
