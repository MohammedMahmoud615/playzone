import 'package:flutter/material.dart';
import 'package:simple_animations/simple_animations.dart';

class BookingDateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final List<int> workingDays;
  final ValueChanged<DateTime> onDateSelected;

  const BookingDateSelector({
    super.key,
    required this.selectedDate,
    required this.workingDays,
    required this.onDateSelected,
  });

  static const List<String> dayNames = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final today = DateTime.now();

    // الأيام السبعة القادمة
    final dates = List.generate(
      7,
      (index) => DateTime(
        today.year,
        today.month,
        today.day + index,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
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

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(x, 0),
                    child: Transform.scale(
                      alignment: Alignment.centerLeft,
                      scale: scale,
                      child: Text(
                        'اختر اليوم',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // =========================================================
          // DATES
          // =========================================================
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              height: 85,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: dates.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final date = dates[index];
            
                  // Dart:
                  // الإثنين = 1 ... الأحد = 7
                  //
                  // نظام المشروع:
                  // السبت = 1 ... الجمعة = 7
                  final projectDay = date.weekday == 6
                      ? 1
                      : date.weekday == 7
                          ? 2
                          : date.weekday + 2;
            
                  final isWorking =
                      workingDays.contains(projectDay);
            
                  final isSelected =
                      DateUtils.isSameDay(date, selectedDate);
            
                  return PlayAnimationBuilder<Movie>(
                    delay: Duration(
                      milliseconds: 120 + (index * 90),
                    ),
                    tween: MovieTween()
                      ..tween(
                        'y',
                        Tween<double>(
                          begin: 60,
                          end: 0,
                        ),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutBack,
                      )
                      ..tween(
                        'scale',
                        Tween<double>(
                          begin: 0.3,
                          end: 1,
                        ),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.elasticOut,
                      )
                      ..tween(
                        'opacity',
                        Tween<double>(
                          begin: 0,
                          end: 1,
                        ),
                        duration: const Duration(milliseconds: 450),
                      ),
                    duration: const Duration(milliseconds: 800),
                    builder: (context, value, child) {
                      final y = value.get('y') as double;
                      final scale = value.get('scale') as double;
                      final opacity = value.get('opacity') as double;
            
                      return Opacity(
                        opacity: opacity.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, y),
                          child: Transform.scale(
                            scale: scale,
                            child: GestureDetector(
                              onTap: isWorking
                                  ? () => onDateSelected(date)
                                  : null,
                              child: AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 250,
                                ),
                                width: 72,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : colorScheme.surface,
                                  borderRadius:
                                      BorderRadius.circular(14),
                                border: Border.all(width: 2,
  color: isSelected
      ? colorScheme.primary
      : colorScheme.onSurface
),
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    // اسم اليوم
                                    Text(
                                      dayNames[date.weekday - 1],
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color: !isWorking
                                            ? colorScheme.onSurface
                                                .withValues(
                                                alpha: 0.24,
                                              )
                                            : isSelected
                                                ? colorScheme
                                                    .onPrimary
                                                : colorScheme
                                                    .onSurface
                                                    .withValues(
                                                    alpha: 0.7,
                                                  ),
                                        fontSize: 11,
                                      ),
                                    ),
            
                                    const SizedBox(height: 5),
            
                                    // رقم اليوم
                                    Text(
                                      '${date.day}',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                        color: !isWorking
                                            ? colorScheme.onSurface
                                                .withValues(
                                                alpha: 0.24,
                                              )
                                            : isSelected
                                                ? colorScheme
                                                    .onPrimary
                                                : colorScheme
                                                    .onSurface,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}