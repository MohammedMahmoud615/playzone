import 'package:flutter/material.dart';

class FootballStageNode extends StatelessWidget {
  const FootballStageNode({
    super.key,
    required this.number,
    required this.isCompleted,
    required this.isCurrent,
    required this.isReward,
    required this.rewardAvailable,
    required this.rewardRedeemed,
    required this.pulseAnimation,
    required this.rewardScaleAnimation,
  });

  final int number;
  final bool isCompleted;
  final bool isCurrent;
  final bool isReward;
  final bool rewardAvailable;
  final bool rewardRedeemed;
  final Animation<double> pulseAnimation;
  final Animation<double> rewardScaleAnimation;

  static const Color navy = Color(0xFF07358B);
  static const Color blue = Color(0xFF0875FF);
  static const Color gold = Color(0xFFFFB52E);
  static const Color green = Color(0xFF00D66F);

  @override
  Widget build(BuildContext context) {
    final isLocked = !isReward && !isCompleted && !isCurrent;

    final Color mainColor;
    final Color innerColor;
    final Color textColor;

    if (isReward) {
      mainColor = gold;
      innerColor = const Color(0xFFFFF4D5);
      textColor = const Color.fromARGB(255, 156, 138, 0);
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
      label = rewardAvailable
          ? 'جاهزة'
          : rewardRedeemed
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
      iconData = rewardAvailable
          ? Icons.workspace_premium_rounded
          : rewardRedeemed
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
          width: isCurrent || (isReward && rewardAvailable) ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: mainColor.withValues(
              alpha: isCurrent || (isReward && rewardAvailable) ? 0.65 : 0.28,
            ),
            blurRadius: isCurrent || (isReward && rewardAvailable) ? 16 : 8,
            spreadRadius: isCurrent || (isReward && rewardAvailable) ? 2 : 0,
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
                Icon(iconData, color: textColor, size: isReward ? 18 : 15),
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
      return ScaleTransition(scale: pulseAnimation, child: stage);
    }
    if (isReward && rewardAvailable) {
      return ScaleTransition(scale: rewardScaleAnimation, child: stage);
    }
    return stage;
  }
}
