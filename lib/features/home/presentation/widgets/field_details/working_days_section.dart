import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class WorkingDaysSection extends StatelessWidget {
  final List<int> workingDays;

  const WorkingDaysSection({
    super.key,
    required this.workingDays,
  });

  static const Map<int, String> days = {
    1: 'السبت',
    2: 'الأحد',
    3: 'الإثنين',
    4: 'الثلاثاء',
    5: 'الأربعاء',
    6: 'الخميس',
    7: 'الجمعة',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =========================================================
          // TITLE
          // =========================================================
          PlayAnimationBuilder<Movie>(
            tween: MovieTween()
              ..tween(
                'x',
                Tween<double>(
                  begin: -80,
                  end: 0,
                ),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
              )
              ..tween(
                'scale',
                Tween<double>(
                  begin: 0.7,
                  end: 1,
                ),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutBack,
              )
              ..tween(
                'opacity',
                Tween<double>(
                  begin: 0,
                  end: 1,
                ),
                duration: const Duration(milliseconds: 500),
              ),
            duration: const Duration(milliseconds: 700),
            builder: (context, value, child) {
              final x = value.get('x') as double;
              final scale = value.get('scale') as double;
              final opacity = value.get('opacity') as double;

              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(x, 0),
                  child: Transform.scale(
                    alignment: Alignment.centerLeft,
                    scale: scale,
                    child: Text(
                      'أيام العمل',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // =========================================================
          // DAYS
          // =========================================================
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: days.entries.map((entry) {
              final isWorking = workingDays.contains(entry.key);
              final index = entry.key - 1;

              return PlayAnimationBuilder<Movie>(
                delay: Duration(
                  milliseconds: 150 + (index * 80),
                ),
                tween: MovieTween()
                  ..tween(
                    'scale',
                    Tween<double>(
                      begin: 0.2,
                      end: 1,
                    ),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.elasticOut,
                  )
                  ..tween(
                    'y',
                    Tween<double>(
                      begin: 40,
                      end: 0,
                    ),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutBack,
                  )
                  ..tween(
                    'opacity',
                    Tween<double>(
                      begin: 0,
                      end: 1,
                    ),
                    duration: const Duration(milliseconds: 400),
                  ),
                duration: const Duration(milliseconds: 700),
                builder: (context, value, child) {
                  final scale = value.get('scale') as double;
                  final y = value.get('y') as double;
                  final opacity = value.get('opacity') as double;

                  return Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, y),
                      child: Transform.scale(
                        scale: scale,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isWorking
                                ? colorScheme.primary.withValues(
                                    alpha: 0.12,
                                  )
                                : colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isWorking
                                  ? colorScheme.primary
                                  : colorScheme.outline.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          ),
                          child: Text(
                            entry.value,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isWorking
                                  ? colorScheme.primary
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.38,
                                    ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}