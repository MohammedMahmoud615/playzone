import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import 'package:playzone/features/home/presentation/blocs/bloc/field_bloc.dart';
import 'package:playzone/features/home/presentation/widgets/field_card.dart';
import 'package:simple_animations/animation_builder/play_animation_builder.dart';

class FeaturedFieldsSection extends StatelessWidget {
  const FeaturedFieldsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.stadium_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 10),
              Text(
                'ملاعبنا المعتمدة',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        BlocBuilder<FieldBloc, FieldState>(
          builder: (context, state) {
            // حالة تحميل الملاعب
            if (state is FieldLoading) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Lottie.asset(
                    'assets/animations/Lodinge.json',
                    width: 200,
                    height: 200,
                  ),
                ),
              );
            }

            // حالة نجاح تحميل الملاعب
            if (state is FieldLoaded) {
              final fields = state.fields;

              // لا توجد ملاعب
              if (fields.isEmpty) {
                return _EmptyFields(
                  onRefresh: () {
                    context.read<FieldBloc>().add(FieldGetAllEvent());
                  },
                );
              }

              // عرض الملاعب مع الأنيميشن
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...List.generate(fields.length, (index) {
                    return PlayAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: Duration(
                        milliseconds: 350 + (index.clamp(0, 4) * 100),
                      ),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 14 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: FieldCard(field: fields[index]),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              );
            }

            // حالة فشل تحميل الملاعب
            if (state is FieldError) {
              return _ErrorFields(
                message: state.message,
                onRetry: () {
                  context.read<FieldBloc>().add(FieldGetAllEvent());
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}

// واجهة عدم وجود ملاعب
class _EmptyFields extends StatelessWidget {
  const _EmptyFields({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.stadium_outlined,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'لا توجد ملاعب متاحة حاليًا',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('تحديث الملاعب'),
            ),
          ],
        ),
      ),
    );
  }
}

// واجهة الخطأ وإعادة المحاولة
class _ErrorFields extends StatelessWidget {
  const _ErrorFields({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PlayAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.errorContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.error.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/animations/404_error_page_with_cat.json',
              width: 140,
              height: 120,
            ),
            const SizedBox(height: 8),
            Text(
              'تعذر تحميل الملاعب',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
