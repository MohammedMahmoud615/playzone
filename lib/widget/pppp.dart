
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FootballStagesPage extends StatefulWidget {
  const FootballStagesPage({super.key});

  @override
  State<FootballStagesPage> createState() => _FootballStagesPageState();
}

class _FootballStagesPageState extends State<FootballStagesPage>
    with TickerProviderStateMixin {
  static const Color navy = Color(0xFF07358B);
  static const Color blue = Color(0xFF0875FF);
  static const Color gold = Color(0xFFFFB52E);
  static const Color green = Color(0xFF00D66F);
  static const Color background = Color(0xFF061A36);

  final SupabaseClient _supabase = Supabase.instance.client;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _rewardController;
  late final Animation<double> _rewardScaleAnimation;
  late final AnimationController _ballController;
  late final AnimationController _celebrationController;

  bool _loading = true;
  bool _requiresLogin = false;
  String? _error;

  int _totalConfirmedBookings = 0;
  int _availableRewardCount = 0;
  int _redeemedRewardCount = 0;
  int _previousAvailableRewardCount = 0;
  bool _hasLoadedInitialData = false;

  @override
  void initState() {
    super.initState();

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

    _ballController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _loadProgress();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rewardController.dispose();
    _ballController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          _requiresLogin = true;
          _loading = false;
        });
        return;
      }

      final results = await Future.wait<dynamic>([
        _supabase
            .from('booking_progress')
            .select('total_confirmed_bookings')
            .eq('user_id', user.id)
            .maybeSingle(),
        _supabase
            .from('booking_rewards')
            .select('status')
            .eq('user_id', user.id)
            .eq('reward_type', 'free_hour'),
      ]);

      final progressRow = results[0] as Map<String, dynamic>?;
      final rewardRows = results[1] as List<dynamic>;

      final rawCount = progressRow?['total_confirmed_bookings'];

      final count = rawCount is num
          ? rawCount.toInt()
          : int.tryParse('$rawCount') ?? 0;

      final availableCount = rewardRows.where((row) {
        return row['status']?.toString() == 'available';
      }).length;

      final redeemedCount = rewardRows.where((row) {
        return row['status']?.toString() == 'redeemed';
      }).length;

      if (!mounted) return;

      final rewardJustEarned = _hasLoadedInitialData &&
          availableCount > _previousAvailableRewardCount;

      setState(() {
        _requiresLogin = false;
        _totalConfirmedBookings = count;
        _availableRewardCount = availableCount;
        _redeemedRewardCount = redeemedCount;
        _previousAvailableRewardCount = availableCount;
        _hasLoadedInitialData = true;
        _loading = false;
      });

      // الاحتفال فقط عند اكتشاف مكافأة جديدة أثناء تحديث الصفحة.
      if (rewardJustEarned) {
        _celebrationController.forward(from: 0);
      }
    } catch (error, stackTrace) {
      debugPrint('FootballStagesPage error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _loading = false;
        _error =
            'تعذر تحميل تقدمك. تحقق من الإنترنت ثم حاول مجددًا.';
      });
    }
  }

  bool get _rewardAvailable => _availableRewardCount > 0;

  bool get _rewardRedeemed => _redeemedRewardCount > 0;

  int get _completedBookings => _totalConfirmedBookings % 10;

  int get _currentStage {
    if (_totalConfirmedBookings > 0 && _completedBookings == 0) {
      return 11;
    }

    return _completedBookings + 1;
  }

  double get _progressValue => _completedBookings / 10.0;

  String get _motivationMessage {
    if (_rewardAvailable) {
      return 'مبروك! لديك $_availableRewardCount ساعة مجانية متاحة 🎁';
    }

    if (_totalConfirmedBookings > 0 && _completedBookings == 0) {
      return _rewardRedeemed
          ? 'استخدمت مكافأتك! أكمل حجوزات جديدة واربح ساعة أخرى ⚽'
          : 'أكملت عشرة حجوزات! تحقق من مكافأتك 🎁';
    }

    final remaining = 10 - _completedBookings;

    if (remaining == 1) {
      return 'باقي حجز مكتمل واحد وتربح ساعة مجانية!';
    }

    return 'باقي $remaining حجوزات مكتملة لتحصل على ساعة مجانية';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: CircularProgressIndicator(color: green),
        ),
      );
    }

    if (_requiresLogin) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(
            'التقدم',
            style: Theme.of(context).textTheme.titleLarge,
          ),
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

    if (_error != null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(
            'التقدم',
            style: Theme.of(context).textTheme.titleLarge,
          ),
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
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadProgress,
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

    return Scaffold(
      backgroundColor: background,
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
                    Offset(0.10, 0.35),
                    Offset(0.28, 0.25),
                    Offset(0.47, 0.25),
                    Offset(0.67, 0.25),
                    Offset(0.84, 0.25),
                    Offset(0.93, 0.40),
                    Offset(0.93, 0.60),
                    Offset(0.80, 0.75),
                    Offset(0.55, 0.75),
                    Offset(0.30, 0.75),
                    Offset(0.10, 0.65),
                  ];

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: FootballPitchPainter(),
                          ),
                        ),

                        // زر تحديث التقدم.
                        Positioned(
                          top: 4,
                          left: 4,
                          child: IconButton(
                            tooltip: 'تحديث التقدم',
                            onPressed: _loadProgress,
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black26,
                            ),
                          ),
                        ),

                        // عنوان المسار.
                        Positioned(
                          top: height * 0.285,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              const Icon(
                                Icons.sports_soccer_rounded,
                                color: Colors.white,
                                size: 34,
                              ),
                              const SizedBox(height: 5),
                              const Text(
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
                              const SizedBox(height: 4),
                              Text(
                                'أكمل 10 حجوزات مكتملة واربح ساعة مجانية',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // رسالة تحفيزية وشريط تقدم متحرك.
                        Positioned(
                          top: height * 0.52,
                          left: width * 0.16,
                          right: width * 0.16,
                          child: Column(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 450),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.18),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  _motivationMessage,
                                  key: ValueKey(_motivationMessage),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _rewardAvailable
                                        ? const Color(0xFFFFE6A3)
                                        : Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: _progressValue,
                                  ),
                                  duration: const Duration(milliseconds: 900),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) {
                                    return LinearProgressIndicator(
                                      value: value,
                                      minHeight: 7,
                                      backgroundColor: Colors.white24,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        green,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$_completedBookings / 10 حجوزات',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // كرة تتحرك على مسار المراحل.
                        Positioned.fill(
                          child: AnimatedBuilder(
                            animation: _ballController,
                            builder: (context, child) {
                              final point = _pointOnTrack(
                                _ballController.value,
                                width,
                                height,
                              );

                              return Stack(
                                children: [
                                  Positioned(
                                    left: point.dx - 13,
                                    top: point.dy - 13,
                                    child: child!,
                                  ),
                                ],
                              );
                            },
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: blue,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: blue.withValues(alpha: 0.65),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.sports_soccer_rounded,
                                color: navy,
                                size: 19,
                              ),
                            ),
                          ),
                        ),

                        // احتفال قصير عند اكتشاف مكافأة جديدة.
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

                        // المراحل.
                        for (int i = 0; i < positions.length; i++)
                          Positioned(
                            left: width * positions[i].dx - stageSize / 2,
                            top: height * positions[i].dy - stageSize / 2,
                            width: stageSize,
                            height: stageSize,
                            child: _buildStage(i + 1),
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
    );
  }

  Offset _pointOnTrack(double t, double width, double height) {
    const points = <Offset>[
      Offset(0.10, 0.35),
      Offset(0.28, 0.25),
      Offset(0.47, 0.25),
      Offset(0.67, 0.25),
      Offset(0.84, 0.25),
      Offset(0.93, 0.40),
      Offset(0.93, 0.60),
      Offset(0.80, 0.75),
      Offset(0.55, 0.75),
      Offset(0.30, 0.75),
      Offset(0.10, 0.65),
    ];

    final scaled = t * points.length;
    final index = scaled.floor() % points.length;
    final nextIndex = (index + 1) % points.length;
    final localT = Curves.easeInOut.transform(
      scaled - scaled.floor(),
    );

    final from = Offset(
      points[index].dx * width,
      points[index].dy * height,
    );

    final to = Offset(
      points[nextIndex].dx * width,
      points[nextIndex].dy * height,
    );

    return Offset.lerp(from, to, localT)!;
  }

  Widget _buildStage(int number) {
    final isReward = number == 11;
    final isCompleted = !isReward && number <= _completedBookings;
    final isCurrent = !isReward && number == _currentStage;
    final isLocked = !isReward && !isCompleted && !isCurrent;

    final Color mainColor;
    final Color innerColor;
    final Color textColor;

    if (isReward) {
      mainColor = gold;
      innerColor = const Color(0xFFFFF4D5);
      textColor = const Color(0xFF9C5700);
    } else if (isCompleted) {
      mainColor = green;
      innerColor = const Color(0xFFE4FFEF);
      textColor = const Color(0xFF075B29);
    } else if (isCurrent) {
      mainColor = blue;
      innerColor = Colors.white;
      textColor = navy;
    } else {
      mainColor = const Color(0xFF9CA9BC);
      innerColor = const Color(0xFFE5E9F0);
      textColor = const Color(0xFF586579);
    }

    final String label;

    if (isReward) {
      label = _rewardAvailable
          ? 'جاهزة'
          : _rewardRedeemed
              ? 'استلمتها'
              : 'مكافأة';
    } else if (isCompleted) {
      label = 'مكتملة';
    } else if (isCurrent) {
      label = 'أنت هنا';
    } else {
      label = 'المرحلة';
    }

    final IconData iconData;

    if (isReward) {
      iconData = _rewardAvailable
          ? Icons.workspace_premium_rounded
          : _rewardRedeemed
              ? Icons.check_circle_rounded
              : Icons.workspace_premium_rounded;
    } else if (isCompleted) {
      iconData = Icons.check_circle_rounded;
    } else if (isLocked) {
      iconData = Icons.lock_outline_rounded;
    } else {
      iconData = Icons.sports_soccer_rounded;
    }

    final stage = AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: mainColor,
        border: Border.all(
          color: isReward
              ? const Color(0xFFFFE6A3)
              : Colors.white.withValues(alpha: 0.9),
          width: isCurrent || (isReward && _rewardAvailable) ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: mainColor.withValues(
              alpha: isCurrent || (isReward && _rewardAvailable)
                  ? 0.65
                  : 0.28,
            ),
            blurRadius:
                isCurrent || (isReward && _rewardAvailable) ? 16 : 8,
            spreadRadius:
                isCurrent || (isReward && _rewardAvailable) ? 2 : 0,
          ),
          const BoxShadow(
            color: Colors.black38,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: innerColor,
          border: Border.all(
            color: mainColor.withValues(alpha: 0.5),
            width: 1.2,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  iconData,
                  color: textColor,
                  size: isReward ? 18 : 15,
                ),
                Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (isCurrent) {
      return ScaleTransition(
        scale: _pulseAnimation,
        child: stage,
      );
    }

    if (isReward && _rewardAvailable) {
      return ScaleTransition(
        scale: _rewardScaleAnimation,
        child: stage,
      );
    }

    return stage;
  }
}

class FootballPitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final grassPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF20A84D),
          Color(0xFF08712D),
          Color(0xFF15923C),
          Color(0xFF075B29),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, grassPaint);

    for (int i = 0; i < 8; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? Colors.white.withValues(alpha: 0.035)
            : Colors.black.withValues(alpha: 0.035);

      canvas.drawRect(
        Rect.fromLTWH(
          size.width * i / 8,
          0,
          size.width / 8,
          size.height,
        ),
        paint,
      );
    }

    final fieldPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final margin = size.width * 0.045;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        margin,
        size.width - margin * 2,
        size.height - margin * 2,
      ),
      fieldPaint,
    );

    canvas.drawLine(
      Offset(size.width / 2, margin),
      Offset(size.width / 2, size.height - margin),
      fieldPaint,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.15,
      fieldPaint,
    );

    final boxWidth = size.width * 0.14;
    final boxHeight = size.height * 0.17;

    canvas.drawRect(
      Rect.fromLTWH(
        margin,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width - margin - boxWidth,
        size.height / 2 - boxHeight / 2,
        boxWidth,
        boxHeight,
      ),
      fieldPaint,
    );

    final trackRect = Rect.fromLTWH(
      size.width * 0.035,
      size.height * 0.25,
      size.width * 0.93,
      size.height * 0.50,
    );

    final track = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(size.height * 0.24),
    );

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF1687FF).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.105
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          12,
        ),
    );

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF04245E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.078,
    );

    canvas.drawRRect(
      track,
      Paint()
        ..color = const Color(0xFF0875FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.060,
    );

    final dashedPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path()..addRRect(track);

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = math.min(distance + 7, metric.length);

        canvas.drawPath(
          metric.extractPath(distance, end),
          dashedPaint,
        );

        distance += 15;
      }
    }
  }

  @override
  bool shouldRepaint(covariant FootballPitchPainter oldDelegate) {
    return false;
  }
}
