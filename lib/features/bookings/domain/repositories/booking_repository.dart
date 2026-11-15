import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';

abstract class BookingRepository {
  Future<Either<Failuer, List<BookedSlotEntity>>> getBookingsForDate({
    required String fieldId,
    required DateTime date,
  });

  Future<Either<Failuer, List<BookingEntity>>> getUserBookings(
    String userId,
    String state, {
    required int page,
    int limit = 10,
  });

  Future<Either<Failuer, BookingEntity>> createBooking(BookingEntity booking);

  Future<Either<Failuer, Unit>> cancelBooking(String bookingId);
}
