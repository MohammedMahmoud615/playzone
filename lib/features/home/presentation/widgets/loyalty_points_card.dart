import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_bloc.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_event.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_state.dart';
import 'package:playzone/features/football_stages/presentation/pages/football_stages_page.dart';
import 'package:playzone/injection_container.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoyaltyPointsCard extends StatefulWidget {
  const LoyaltyPointsCard({super.key});

  @override
  State<LoyaltyPointsCard> createState() => _LoyaltyPointsCardState();
}

class _LoyaltyPointsCardState extends State<LoyaltyPointsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _ballAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _ballAnimation = Tween<double>(
      begin: -4,
      end: 4,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            final userId = Supabase.instance.client.auth.currentUser?.id;

            if (userId == null) {
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider(
                  create: (_) =>
                      sl<FootballStagesBloc>()
                        ..add(LoadFootballStagesProgress(userId)),
                  child: const FootballStagesPage(),
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.primary.withValues(alpha: 0.35)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.primary.withValues(alpha: isDark ? 0.13 : 0.06),
                  colors.surface,
                ],
              ),
            ),
            child: Row(
              children: [
            AnimatedBuilder(
  animation: _ballAnimation,
  builder: (context, child) {
    return Transform.translate(
      offset: Offset(0, _ballAnimation.value),
      child: child,
    );
  },
  child: BlocBuilder<FootballStagesBloc, FootballStagesState>(
    builder: (context, state) {
      final rewardCount = state is FootballStagesLoaded
          ? state.progress.availableRewardCount
          : 0;

      return Badge(
        isLabelVisible: rewardCount > 0,
        label: Row(
          children: [
            Text('$rewardCount'),
            SizedBox(width: 1,),
            Icon(Icons.emoji_events_rounded,size: 15,color:Colors.white,)
          ],
        ),
        backgroundColor: Colors.red,
        alignment: AlignmentDirectional.topEnd,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.sports_soccer_rounded,
            color: colors.primary,
            size: 26,
          ),
        ),
      );
    },
  ),
),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'بطولة التحدي',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'احجز، تقدّم، واربح المكافآت',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: colors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
