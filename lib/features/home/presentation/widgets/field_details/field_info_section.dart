import 'package:flutter/material.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:simple_animations/simple_animations.dart';

class FieldInfoSection extends StatelessWidget {
  final FieldEntity field;

  const FieldInfoSection({
    super.key,
    required this.field,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        
          Row(
            children: [
              Expanded(
                child: PlayAnimationBuilder<Movie>(
                  tween: MovieTween()
                    ..tween(
                      'x',
                      Tween<double>(
                        begin: -120,
                        end: 0,
                      ),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutBack,
                    )
                    ..tween(
                      'scale',
                      Tween<double>(
                        begin: 0.6,
                        end: 1,
                      ),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.elasticOut,
                    )
                    ..tween(
                      'opacity',
                      Tween<double>(
                        begin: 0,
                        end: 1,
                      ),
                      duration: const Duration(milliseconds: 500),
                    ),
                  duration: const Duration(milliseconds: 900),
                  builder: (context, value, child) {
                    final x = value.get('x') as double;
                    final scale = value.get('scale') as double;
                    final opacity = value.get('opacity') as double;

                    return Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(x, 0),
                        child: Transform.scale(
                          scale: scale,
                          child: _InfoCard(
                            icon: Icons.payments_outlined,
                            title: 'السعر',
                            value:
                                '${field.pricePerHour} ريال / ساعة',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: PlayAnimationBuilder<Movie>(
                  delay: const Duration(milliseconds: 150),
                  tween: MovieTween()
                    ..tween(
                      'x',
                      Tween<double>(
                        begin: 120,
                        end: 0,
                      ),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutBack,
                    )
                    ..tween(
                      'scale',
                      Tween<double>(
                        begin: 0.6,
                        end: 1,
                      ),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.elasticOut,
                    )
                    ..tween(
                      'opacity',
                      Tween<double>(
                        begin: 0,
                        end: 1,
                      ),
                      duration: const Duration(milliseconds: 500),
                    ),
                  duration: const Duration(milliseconds: 900),
                  builder: (context, value, child) {
                    final x = value.get('x') as double;
                    final scale = value.get('scale') as double;
                    final opacity = value.get('opacity') as double;

                    return Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(x, 0),
                        child: Transform.scale(
                          scale: scale,
                          child: _InfoCard(
                            icon: Icons.access_time,
                            title: 'الدوام',
                            value:
                                '${field.openingTime} - ${field.closingTime}',
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // =========================================================
          // DESCRIPTION
          // =========================================================
          if (field.description != null &&
              field.description!.isNotEmpty) ...[
            const SizedBox(height: 20),

            PlayAnimationBuilder<Movie>(
              delay: const Duration(milliseconds: 400),
              tween: MovieTween()
                ..tween(
                  'y',
                  Tween<double>(
                    begin: 80,
                    end: 0,
                  ),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutBack,
                )
                ..tween(
                  'scale',
                  Tween<double>(
                    begin: 0.8,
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
                  duration: const Duration(milliseconds: 600),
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
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'عن الملعب',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            field.description!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(
            alpha: 0.35,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurface.withValues(
                alpha: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}