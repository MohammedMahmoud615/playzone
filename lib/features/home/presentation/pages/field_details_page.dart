
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:playzone/core/utils/slot_generator.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_event.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_state.dart';
import 'package:playzone/features/bookings/presentation/widgets/booking_bottom_bar.dart';
import 'package:playzone/features/bookings/presentation/widgets/time_slots_section.dart';

import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/presentation/blocs/bloc/field_bloc.dart';
import 'package:playzone/features/home/presentation/widgets/field_details/booking_date_selector.dart';
import 'package:playzone/features/home/presentation/widgets/field_details/field_details_header.dart';
import 'package:playzone/features/home/presentation/widgets/field_details/field_info_section.dart';
import 'package:playzone/features/home/presentation/widgets/field_details/working_days_section.dart';

class FieldDetailsPage extends StatefulWidget {
  final FieldEntity field;

  const FieldDetailsPage({
    super.key,
    required this.field,
  });

  @override
  State<FieldDetailsPage> createState() => _FieldDetailsPageState();
}

class _FieldDetailsPageState extends State<FieldDetailsPage> {
  late DateTime _selectedDate;

  TimeSlot? _selectedSlot;

  int _availableFreeHourRewards = 0;

  bool _isFreeBookingLoading = false;
  bool _isBookingSubmitting = false;

  SupabaseClient get _supabase => Supabase.instance.client;

  @override
  void initState() {
    super.initState();

    _selectedDate = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadField();
      _loadBookings();
      _loadAvailableFreeHourRewards();
    });
  }

  // تحديث بيانات الملعب
  void _loadField() {
    if (!mounted) return;

    final fieldId = int.tryParse(widget.field.id.toString());

    if (fieldId == null) {
      return;
    }

    context.read<FieldBloc>().add(
      GetFieldByIdEvent(fieldId: fieldId),
    );
  }

  // تحميل الحجوزات
  void _loadBookings() {
    if (!mounted) return;

    context.read<BookingBloc>().add(
      GetBookingsForDateEvent(
        fieldId: widget.field.id.toString(),
        date: _selectedDate,
      ),
    );
  }

  // تحميل المكافآت المجانية
  Future<void> _loadAvailableFreeHourRewards() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _availableFreeHourRewards = 0;
      });

      return;
    }

    try {
      final result = await _supabase.rpc(
        'get_available_free_hour_rewards',
      );

      if (!mounted) return;

      setState(() {
        _availableFreeHourRewards =
            result is num ? result.toInt() : 0;
      });
    } catch (e) {

      if (!mounted) return;

      setState(() {
        _availableFreeHourRewards = 0;
      });
    }
  }

  // اختيار التاريخ
  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedSlot = null;
    });

    _loadBookings();
  }

  // اختيار الوقت
  void _onSlotSelected(TimeSlot? slot) {
    setState(() {
      _selectedSlot = slot;
    });
  }

  // ===========================================================
  // أنيميشن نجاح الحجز
  // ===========================================================

  Future<void> _showSuccessAnimation(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        Future.delayed(const Duration(seconds: 2), () {
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
        });

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(dialogContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/animations/Payment Successful.json',
                  width: 220,
                  height: 220,
                  repeat: false,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 12),

                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(dialogContext)
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===========================================================
  // تأكيد الحجز العادي
  // ===========================================================

  void _onConfirmBooking(
    FieldEntity field, {
    required double depositAmount,
  }) {
    if (_isBookingSubmitting) return;

    if (_selectedSlot == null) {
      _showMessage('يرجى اختيار وقت الحجز أولاً');
      return;
    }

    final user = _supabase.auth.currentUser;

    if (user == null) {
      _showMessage('يرجى تسجيل الدخول أولاً');
      return;
    }

    if (depositAmount <= 0 ||
        depositAmount > field.pricePerHour) {
      _showMessage('مبلغ العربون غير صحيح');
      return;
    }

    final slot = _selectedSlot!;

    final booking = BookingEntity(
      fieldId: field.id.toString(),
      userId: user.id,
      bookingDate: _selectedDate,
      startTime: slot.startTime,
      endTime: slot.endTime,
      price: field.pricePerHour,
      depositAmount: depositAmount,
      status: 'pending',
      fieldName: field.name,
    );

    setState(() {
      _isBookingSubmitting = true;
    });

    context.read<BookingBloc>().add(
      CreateBookingEvent(booking: booking),
    );
  }

  // ===========================================================
  // حجز الساعة المجانية
  // ===========================================================

  Future<void> _onConfirmFreeBooking(
    FieldEntity field, {
    required TimeSlot slot,
  }) async {
    if (_isFreeBookingLoading || _isBookingSubmitting) return;

    final user = _supabase.auth.currentUser;

    if (user == null) {
      _showMessage('يرجى تسجيل الدخول أولاً');
      return;
    }

    if (_availableFreeHourRewards <= 0) {
      _showMessage('لا توجد لديك ساعة مجانية متاحة');
      return;
    }

    setState(() {
      _isFreeBookingLoading = true;
    });

    try {
      await _supabase.rpc(
        'create_free_hour_booking',
        params: {
          'p_field_id': int.parse(field.id.toString()),
          'p_booking_date': _formatDate(_selectedDate),
          'p_start_time': _formatTime(slot.startTime),
          'p_end_time': _formatTime(slot.endTime),
        },
      );

      if (!mounted) return;

      setState(() {
        _selectedSlot = null;
      });

      _loadBookings();
      await _loadAvailableFreeHourRewards();

      if (!mounted) return;

      await _showSuccessAnimation(
        'تم حجز الساعة المجانية بنجاح',
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;


      _showMessage(_getFreeBookingErrorMessage(e.message));

      _loadBookings();
      await _loadAvailableFreeHourRewards();
    } catch (e) {
      if (!mounted) return;


      _showMessage('تعذر إتمام الحجز، حاول مرة أخرى');
    } finally {
      if (mounted) {
        setState(() {
          _isFreeBookingLoading = false;
        });
      }
    }
  }

  // تنسيق التاريخ
  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // تنسيق الوقت
  String _formatTime(String time) {
    final normalized = time.trim();
    final parts = normalized.split(':');

    if (parts.length == 2) {
      return '$normalized:00';
    }

    return normalized;
  }

  // عرض رسالة
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  // رسائل أخطاء الحجز المجاني
  String _getFreeBookingErrorMessage(String message) {
    final error = message.toLowerCase();

    if (error.contains('no available reward') ||
        error.contains('reward not available')) {
      return 'لا توجد لديك ساعة مجانية متاحة';
    }

    if (error.contains('overlap') ||
        error.contains('already booked') ||
        error.contains('booking conflict')) {
      return 'هذا الوقت محجوز بالفعل، اختر وقتاً آخر';
    }

    if (error.contains('working day') ||
        error.contains('closed')) {
      return 'الملعب مغلق في هذا اليوم';
    }

    if (error.contains('outside opening hours') ||
        error.contains('opening hours')) {
      return 'الوقت المختار خارج ساعات عمل الملعب';
    }

    if (error.contains('one hour') ||
        error.contains('exactly one hour')) {
      return 'المكافأة مخصصة لحجز ساعة واحدة فقط';
    }

    return 'تعذر إتمام الحجز المجاني: $message';
  }

  // ===========================================================
  // الصفحة
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final FieldEntity field = widget.field;

    return BlocListener<BookingBloc, BookingState>(
      listener: (context, state) {
        if (state is BookingCreatedSuccess) {
          setState(() {
            _isBookingSubmitting = false;
            _selectedSlot = null;
          });

          _loadBookings();

          _showSuccessAnimation(
            'تم إنشاء الحجز بنجاح',
          );
        }

        if (state is BookingError) {
          setState(() {
            _isBookingSubmitting = false;
          });

          _showMessage(state.message);
          // _loadBookings();
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: FieldDetailsHeader(field: field),
                ),

                SliverToBoxAdapter(
                  child: FieldInfoSection(field: field),
                ),

                SliverToBoxAdapter(
                  child: WorkingDaysSection(
                    workingDays: field.workingDays,
                  ),
                ),

                SliverToBoxAdapter(
                  child:  widget.field.isActive? BookingDateSelector(
                    selectedDate: _selectedDate,
                    workingDays: field.workingDays,
                    onDateSelected: _onDateSelected,
                  ):SizedBox(),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: widget.field.isActive? TimeSlotsSection(
                      field: field,
                      selectedDate: _selectedDate,
                      selectedSlot: _selectedSlot,
                      onSlotSelected: _onSlotSelected,
                    ):SizedBox(),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
              ],
            ),
          ),

          bottomNavigationBar: widget.field.isActive? BookingBottomBar(
            field: field,
            selectedSlot: _selectedSlot,
            hasFreeHourReward: _availableFreeHourRewards > 0,

            onConfirmBooking: (depositAmount) {
              _onConfirmBooking(
                field,
                depositAmount: depositAmount,
              );
            },

            onFreeBooking: () {
              if (_selectedSlot == null) {
                _showMessage('يرجى اختيار وقت الحجز أولاً');
                return;
              }

              _onConfirmFreeBooking(
                field,
                slot: _selectedSlot!,
              );
            },
          ):SizedBox.square(),
        ),
      ),
    );
  }
}
