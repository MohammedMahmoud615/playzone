import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/exception.dart';
import 'package:playzone/features/bookings/data/models/booking_model.dart';
import 'package:playzone/features/bookings/data/models/booked_slot_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BookingRemoteDataSource {
  Future<List<BookedSlotModel>> getBookingsForDate({
    required String fieldId,
    required DateTime date,
  });

  Future<List<BookingModel>> getUserBookings(
    String userId,
    String state, {
    required int page,
    int limit = 10,
  });

  Future<BookingModel> createBooking(BookingModel booking);

  Future<int> getAvailableFreeHourRewards();

  Future<BookingModel> createFreeHourBooking({
    required String fieldId,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
  });
  Future<List<BookedSlotModel>> getAvailableSlots({
    required String fieldId,
    required DateTime date,
  });

  Future<Unit> cancelBooking(String bookingId);
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final SupabaseClient supabase;

  BookingRemoteDataSourceImpl({required this.supabase});

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<List<BookedSlotModel>> getBookingsForDate({
    required String fieldId,
    required DateTime date,
  }) async {
    final result = await supabase.rpc(
      'get_booked_slots',
      params: {
        'p_field_id': int.parse(fieldId),
        'p_booking_date': _formatDate(date),
      },
    );

    return (result as List)
        .map((row) => BookedSlotModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  @override
  Future<List<BookingModel>> getUserBookings(
    String userId,
    String state, {
    required int page,
    int limit = 10,
  }) async {
    try {
      final from = page * limit;
      final to = from + limit - 1;

      final response = await supabase
          .from('bookings')
          .select('*, fields:field_id(*)')
          .eq('user_id', userId)
          .eq('status', state)
          .order('booking_date', ascending: false)
          .order('start_time', ascending: false)
          .range(from, to);

      return (response as List)
          .map((json) => BookingModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<BookingModel> createBooking(BookingModel booking) async {
    try {
      final fieldResponse = await supabase
          .from('fields')
          .select('is_active')
          .eq('id', int.parse(booking.fieldId))
          .single();

      final isActive = fieldResponse['is_active'] as bool? ?? false;

      if (!isActive) {
        throw InactiveFieldException();
      }

      final response = await supabase
          .from('bookings')
          .insert(booking.toJson())
          .select('*, fields:field_id(*)')
          .single();

      return BookingModel.fromJson(Map<String, dynamic>.from(response));
    } on InactiveFieldException {
      rethrow;
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<int> getAvailableFreeHourRewards() async {
    final result = await supabase.rpc('get_available_free_hour_rewards');

    return (result as num).toInt();
  }

  @override
  Future<BookingModel> createFreeHourBooking({
    required String fieldId,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
  }) async {
    try {
      final response = await supabase.rpc(
        'create_free_hour_booking',
        params: {
          'p_field_id': int.parse(fieldId),
          'p_booking_date': _formatDate(bookingDate),
          'p_start_time': startTime,
          'p_end_time': endTime,
        },
      );

      return BookingModel.fromJson(Map<String, dynamic>.from(response as Map));
    } catch (e) {
      throw ServerException();
    }
  }

  @override
  Future<Unit> cancelBooking(String bookingId) async {
    await supabase
        .from('bookings')
        .update({'status': 'cancelled'})
        .eq('id', int.parse(bookingId));

    return unit;
  }

  @override
  Future<List<BookedSlotModel>> getAvailableSlots({
    required String fieldId,
    required DateTime date,
  }) async {
    final result = await supabase.rpc(
      'get_available_slots',
      params: {
        'p_field_id': int.parse(fieldId),
        'p_booking_date': _formatDate(date),
      },
    );

    return (result as List)
        .map((row) => BookedSlotModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }
}
