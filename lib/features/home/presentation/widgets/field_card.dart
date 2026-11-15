import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/presentation/blocs/bloc/field_bloc.dart';
import 'package:playzone/features/home/presentation/pages/field_details_page.dart';
import 'package:playzone/injection_container.dart';
import 'package:simple_animations/simple_animations.dart';

class FieldCard extends StatelessWidget {
  final FieldEntity field;

  const FieldCard({super.key, required this.field});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => sl<FieldBloc>()),
                  BlocProvider(create: (_) => sl<BookingBloc>()),
                ],
                child: FieldDetailsPage(field: field),
              ),
            ),
          );
        },
        child: Card(
          elevation: 2,
          shadowColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =========================================================
              // صورة الملعب مع Hero والأنيميشن والتدرج اللوني (ShaderMask) والشارات
              // =========================================================
              Stack(
                children: [
                  PlayAnimationBuilder<Movie>(
                    tween: MovieTween()
                      ..tween(
                        'scale',
                        Tween<double>(begin: 0.92, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                      )
                      ..tween(
                        'opacity',
                        Tween<double>(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                      ),
                    duration: const Duration(milliseconds: 700),
                    builder: (context, value, child) {
                      final scale = value.get('scale') as double;
                      final opacity = (value.get('opacity') as double).clamp(
                        0.0,
                        1.0,
                      );

                      return Opacity(
                        opacity: opacity,
                        child: Transform.scale(
                          scale: scale,
                          child: Hero(
                            tag: 'field_image_${field.id}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  return const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white,
                                      Colors.white,
                                      Colors.transparent,
                                    ],
                                    stops: [0.0, 0.80, 1.0],
                                  ).createShader(bounds);
                                },
                                blendMode: BlendMode.dstIn,
                                child: field.imageUrl.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: field.imageUrl,
                                        width: double.infinity,
                                        height: 150,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Container(
                                          width: double.infinity,
                                          height: 150,
                                          color: Colors.grey.shade200,
                                          child: Center(
                                            child: Lottie.asset(
                                              'assets/animations/soccer_loader.json',
                                              width: 50,
                                              height: 50,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(
                                              Icons.image_not_supported,
                                              size: 40,
                                            ),
                                      )
                                    : Image.asset(
                                        'assets/images/unnamed.webp',
                                        width: double.infinity,
                                        height: 150,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // الشارات فوق الصورة مباشرة بشكل صحيح بدون إحداث مساحة فارغة
                  Positioned(
                    top: 10,
                    right: 10,
                    child: PlayAnimationBuilder<Movie>(
                      tween: MovieTween()
                        ..tween(
                          'x',
                          Tween<double>(begin: 30, end: 0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                        )
                        ..tween(
                          'opacity',
                          Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                        ),
                      duration: const Duration(milliseconds: 600),
                      builder: (context, value, child) {
                        final x = value.get('x') as double;
                        final opacity = (value.get('opacity') as double).clamp(
                          0.0,
                          1.0,
                        );

                        return Opacity(
                          opacity: opacity,
                          child: Transform.translate(
                            offset: Offset(x, 0),
                            child: _StatusBadge(
                              color: field.isActive
                                  ? colorScheme.primary
                                  : Colors.red,
                              icon: Icons.circle,

                              isActive: field.isActive,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              // =========================================================
              // محتوى الكارد (الكلام) مع المسافات الداخلية
              // =========================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // =========================================================
                    // اسم الملعب وحالته
                    // =========================================================
                    PlayAnimationBuilder<Movie>(
                      delay: const Duration(milliseconds: 150),
                      tween: MovieTween()
                        ..tween(
                          'y',
                          Tween<double>(begin: 20, end: 0),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                        )
                        ..tween(
                          'opacity',
                          Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                        ),
                      duration: const Duration(milliseconds: 600),
                      builder: (context, value, child) {
                        final y = value.get('y') as double;
                        final opacity = (value.get('opacity') as double).clamp(
                          0.0,
                          1.0,
                        );

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Opacity(
                                opacity: opacity,
                                child: Transform.translate(
                                  offset: Offset(0, y),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
                                      4,
                                      8,
                                      0,
                                    ),
                                    child: Text(
                                      field.name,
                                      style: theme.textTheme.headlineSmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        );
                      },
                    ),

                    // =========================================================
                    // الوصف (الموقع)
                    // =========================================================
                    PlayAnimationBuilder<Movie>(
                      delay: const Duration(milliseconds: 280),
                      tween: MovieTween()
                        ..tween(
                          'y',
                          Tween<double>(begin: 15, end: 0),
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeOutCubic,
                        )
                        ..tween(
                          'opacity',
                          Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                        ),
                      duration: const Duration(milliseconds: 550),
                      builder: (context, value, child) {
                        final y = value.get('y') as double;
                        final opacity = (value.get('opacity') as double).clamp(
                          0.0,
                          1.0,
                        );

                        return Opacity(
                          opacity: opacity,
                          child: Transform.translate(
                            offset: Offset(0, y),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'أمام مستشفى الأنهار، طريق صنعاء، الحديدة، اليمن',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // =========================================================
                    // السعر
                    // =========================================================
                    PlayAnimationBuilder<Movie>(
                      delay: const Duration(milliseconds: 350),
                      tween: MovieTween()
                        ..tween(
                          'y',
                          Tween<double>(begin: 15, end: 0),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                        )
                        ..tween(
                          'opacity',
                          Tween<double>(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOut,
                        ),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, value, child) {
                        final y = value.get('y') as double;
                        final opacity = (value.get('opacity') as double).clamp(
                          0.0,
                          1.0,
                        );

                        return Opacity(
                          opacity: opacity,
                          child: Transform.translate(
                            offset: Offset(0, y),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${field.pricePerHour.toStringAsFixed(0)} ريال / ساعة',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'عرض التفاصيل',
                                      style: TextStyle(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// شارة حالة الملعب
// ===========================================================================
class _StatusBadge extends StatelessWidget {
  final Color color;
  final IconData icon;
  final bool isActive;

  const _StatusBadge({
    required this.color,
    required this.icon,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: isActive ? Colors.green : Theme.of(context).colorScheme.error,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 12, color: isActive ? Colors.green : Colors.red),
          const SizedBox(width: 2),
          Text(
            isActive ? 'متاح اليوم' : 'غير متاح',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
