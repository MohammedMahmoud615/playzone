import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playzone/core/utils/slot_generator.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:simple_animations/simple_animations.dart';

class BookingCard extends StatelessWidget {
  final BookingEntity booking;

  const BookingCard({super.key, required this.booking});

  Color _getStatusColor(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status.toLowerCase()) {
      case 'no_show':
      case 'فاتك الحجز':
        return colorScheme.error;
      case 'completed':
      case 'مكتمل':
        return colorScheme.primary;
        case 'confirmed':
      case 'حجز مجاني':
        return Colors.deepPurpleAccent;

      case 'pending':
      case 'انتظار الحجز':
        return Colors.orange;

      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'no_show':
        return 'فاتك الحجز';

      case 'completed':
        return 'مكتمل';
          case 'confirmed':
      return 'حجز مجاني';

          case 'pending':
        return 'انتظار الحجز';

      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final statusColor = _getStatusColor(context, booking.status);

    final formattedDate = DateFormat(
      'EEEE، d MMMM yyyy',
      'ar',
    ).format(booking.bookingDate);

    final startMinutes = SlotGenerator.timeToMinutes(booking.startTime);

    final endMinutes = SlotGenerator.timeToMinutes(booking.endTime);

    final timeStr = SlotGenerator.formatSlotTime(
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );

  
    return PlayAnimationBuilder<Movie>(
      tween: MovieTween()
        ..tween(
          'y',
          Tween<double>(begin: 80, end: 0),
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeOutBack,
        )
        ..tween(
          'scale',
          Tween<double>(begin: 0.88, end: 1),
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeOutBack,
        )
        ..tween(
          'opacity',
          Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        )
        ..tween(
          'rotation',
          Tween<double>(begin: 0.02, end: 0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutBack,
        ),
      duration: const Duration(milliseconds: 750),
      builder: (context, value, child) {
        final y = value.get('y') as double;
        final scale = value.get('scale') as double;
        final opacity = value.get('opacity') as double;
        final rotation = value.get('rotation') as double;

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, y),
            child: Transform.scale(
              scale: scale,
              child: Transform.rotate(
                angle: rotation,
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // =================================================
                        // HEADER
                        // =================================================
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.fieldName ?? 'ملعب كرة قدم',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // =================================================
                            // STATUS
                            // =================================================
                            PlayAnimationBuilder<Movie>(
                              delay: const Duration(milliseconds: 250),
                              tween: MovieTween()
                                ..tween(
                                  'scale',
                                  Tween<double>(begin: 0.2, end: 1),
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.elasticOut,
                                )
                                ..tween(
                                  'rotation',
                                  Tween<double>(begin: -0.4, end: 0),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeOutBack,
                                ),
                              duration: const Duration(milliseconds: 700),
                              builder: (context, value, child) {
                                final scale = value.get('scale') as double;
                                final rotation =
                                    value.get('rotation') as double;

                                return Transform.rotate(
                                  angle: rotation,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: statusColor.withValues(
                                            alpha: 0.35,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: statusColor,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _getStatusText(booking.status),
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: statusColor,
                                                  fontWeight: FontWeight.w700,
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

                        const SizedBox(height: 16),

                        // =================================================
                        // DATE
                        // =================================================
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 17,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                formattedDate,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // =================================================
                        // TIME
                        // =================================================
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 17,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                timeStr,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        Divider(height: 1, color: colorScheme.outline),

                        const SizedBox(height: 15),

                        // =================================================
                        // CODE + PRICE
                        // =================================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Booking Code
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'رمز الحجز',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                   booking.bookingCode!,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),

                            // Price
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'السعر',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${booking.price.toStringAsFixed(0)} ريال',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // =================================================
                        // CANCELLED MESSAGE
                        // =================================================
                        
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
