import 'package:flutter/material.dart';

class FootballProgressHeader extends StatelessWidget {
  const FootballProgressHeader({
    super.key,
    required this.motivationMessage,
    required this.completedBookings,
    required this.progressValue,
    required this.rewardAvailable,
  });

  final String motivationMessage;
  final int completedBookings;
  final double progressValue;
  final bool rewardAvailable;

  static const Color green = Color(0xFF00D66F);

  @override
  Widget build(BuildContext context) {
    return Column(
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
            motivationMessage,
            key: ValueKey(motivationMessage),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: rewardAvailable
                  ? const Color(0xFFFFE6A3)
                  : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              shadows: const [
                Shadow(color: Colors.black54, blurRadius: 5),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progressValue),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(green),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 1),
        Text(
          '$completedBookings / 10 حجوزات',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
