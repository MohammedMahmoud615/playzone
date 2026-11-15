import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:playzone/core/utils/slot_generator.dart';
import 'package:playzone/core/utils/working_days_helper.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:simple_animations/simple_animations.dart';

class TimeSlotsSection extends StatelessWidget {
  final FieldEntity field;
  final DateTime selectedDate;
  final TimeSlot? selectedSlot;
  final ValueChanged<TimeSlot?> onSlotSelected;

  const TimeSlotsSection({
    super.key,
    required this.field,
    required this.selectedDate,
    required this.selectedSlot,
    required this.onSlotSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // =========================================================
    // التحقق هل الملعب يعمل في هذا اليوم
    // =========================================================

    final bool isWorking =
        WorkingDaysHelper.isFieldWorkingOnDate(
      field.workingDays,
      selectedDate,
    );

    if (!isWorking) {
      return _buildClosedDay(
        context,
        theme,
        colorScheme,
      );
    }

    // =========================================================
    // الحجوزات
    // =========================================================

    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        // -------------------------------------------------------
        // Loading
        // -------------------------------------------------------

        if (state is BookingLoading) {
          return _buildLoading(
            context,
            theme,
            colorScheme,
          );
        }

        // -------------------------------------------------------
        // Error
        // -------------------------------------------------------

        if (state is BookingError) {
          return _buildError(
            context,
            theme,
            colorScheme,
            state.message,
          );
        }

        // -------------------------------------------------------
        // Loaded
        // -------------------------------------------------------

if (state is BookingsLoaded) {
  final List<BookedSlotEntity> bookedSlots = state.bookings;

  final slots = SlotGenerator.generateSlots(
    openingTime: field.openingTime,
    closingTime: field.closingTime,
    selectedDate: selectedDate,
    bookedSlots: bookedSlots,
    workingDays: field.workingDays,
  );

  return _buildSlots(
    context,
    theme,
    colorScheme,
    slots,
  );
}

        return _buildLoading(
          context,
          theme,
          colorScheme,
        );
      },
    );
  }

  // ===========================================================
  // Closed Day
  // ===========================================================

  Widget _buildClosedDay(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return PlayAnimationBuilder<Movie>(
      tween: MovieTween()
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
          duration: const Duration(milliseconds: 500),
        ),
      duration: const Duration(milliseconds: 700),
      builder: (context, value, child) {
        final scale = value.get('scale') as double;
        final opacity = value.get('opacity') as double;

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(20),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    color: colorScheme.onSurface.withValues(
                      alpha: 0.38,
                    ),
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'الملعب مغلق في هذا اليوم',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(
                        alpha: 0.6,
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // Loading
  // ===========================================================

  Widget _buildLoading(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return PlayAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 30,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outline.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
            child: Lottie.asset(
                      'assets/animations/Lodinge.json',
                      width: 100,height: 100 
                    ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // Error
  // ===========================================================

  Widget _buildError(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    String message,
  ) {
    return PlayAnimationBuilder<Movie>(
      tween: MovieTween()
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
          duration: const Duration(milliseconds: 500),
        ),
      duration: const Duration(milliseconds: 700),
      builder: (context, value, child) {
        final scale = value.get('scale') as double;
        final opacity = value.get('opacity') as double;

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.error.withValues(
                    alpha: 0.3,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: colorScheme.error,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تعذر تحميل أوقات الحجز',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(
                        alpha: 0.54,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // Slots
  // ===========================================================

  Widget _buildSlots(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    List<TimeSlot> slots,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // =======================================================
        // TITLE
        // =======================================================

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
                    'اختر وقت الحجز',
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

        const SizedBox(height: 12),

        // =======================================================
        // EMPTY
        // =======================================================

        if (slots.isEmpty)
          PlayAnimationBuilder<Movie>(
            tween: MovieTween()
              ..tween(
                'scale',
                Tween<double>(
                  begin: 0.7,
                  end: 1,
                ),
                duration: const Duration(milliseconds: 700),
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
            duration: const Duration(milliseconds: 700),
            builder: (context, value, child) {
              final scale = value.get('scale') as double;
              final opacity = value.get('opacity') as double;

              return Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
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
                      children: [
                        Icon(
                          Icons.event_busy_outlined,
                          color: colorScheme.onSurface.withValues(
                            alpha: 0.38,
                          ),
                          size: 32,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'لا توجد أوقات متاحة',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          )
        else
          // =====================================================
          // SLOTS LIST
          // =====================================================

        Directionality(
  textDirection: TextDirection.rtl,
  child: Column(
    children: List.generate(slots.length, (index) {
      final TimeSlot slot = slots[index];

      final bool isSelected =
          selectedSlot?.startTime == slot.startTime &&
          selectedSlot?.endTime == slot.endTime;

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _TimeSlotItem(
          slot: slot,
          isSelected: isSelected,
          index: index,
          onTap: () {
            if (!slot.isAvailable) return;

            onSlotSelected(
              isSelected ? null : slot,
            );
          },
        ),
      );
    }),
  ),
),
      ],
    );
  }
}

// =============================================================
// Time Slot Item
// =============================================================

class _TimeSlotItem extends StatelessWidget {
  final TimeSlot slot;
  final bool isSelected;
  final int index;
  final VoidCallback onTap;

  const _TimeSlotItem({
    required this.slot,
    required this.isSelected,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bool isBooked = slot.isBooked;
    final bool isPast = slot.isPast;
    final bool disabled = isBooked || isPast;

    final Color borderColor = isSelected
        ? colorScheme.primary
        : isBooked
            ? colorScheme.error.withValues(alpha: 0.35)
            : colorScheme.outline.withValues(alpha: 0.35);

    final Color iconColor = isBooked
        ? colorScheme.error
        : isPast
            ? colorScheme.onSurface.withValues(alpha: 0.3)
            : isSelected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.6);

    final Color statusColor = isBooked
        ? colorScheme.error
        : isPast
            ? colorScheme.onSurface.withValues(alpha: 0.3)
            : isSelected
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.6);

    return PlayAnimationBuilder<Movie>(
      delay: Duration(
        milliseconds: 100 + (index * 70),
      ),
      tween: MovieTween()
        ..tween(
          'x',
          Tween<double>(
            begin: 100,
            end: 0,
          ),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutBack,
        )
        ..tween(
          'scale',
          Tween<double>(
            begin: 0.85,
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
          duration: const Duration(milliseconds: 400),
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
              scale: scale,
              child: Opacity(
                opacity: disabled ? 0.65 : 1,
                child: InkWell(
                  onTap: disabled ? null : onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary.withValues(
                              alpha: 0.15,
                            )
                          : colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // =================================================
                        // ICON
                        // =================================================

                        Icon(
                          isBooked
                              ? Icons.lock_outline
                              : isPast
                                  ? Icons.history
                                  : isSelected
                                      ? Icons.check_circle
                                      : Icons.access_time,
                          color: iconColor,
                        ),

                        const SizedBox(width: 12),

                        // =================================================
                        // TIME
                        // =================================================

                        Expanded(
                          child: Text(
                            slot.displayTime,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: disabled
                                  ? colorScheme.onSurface.withValues(
                                      alpha: 0.3,
                                    )
                                  : colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        // =================================================
                        // STATUS
                        // =================================================

                        Text(
                          isBooked
                              ? 'محجوز'
                              : isPast
                                  ? 'منتهي'
                                  : isSelected
                                      ? 'تم الاختيار'
                                      : 'متاح',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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