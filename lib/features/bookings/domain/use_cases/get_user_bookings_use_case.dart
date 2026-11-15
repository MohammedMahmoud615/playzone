
import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';

class GetUserBookingsUseCase {
  final BookingRepository bookingRepository;

  GetUserBookingsUseCase({required this.bookingRepository});

  Future<Either<Failuer, List<BookingEntity>>> call(
    String userId,
    String state, {
    required int page,
    int limit = 10,
  }) async {
    return await bookingRepository.getUserBookings(
      userId,
      state,
      page: page,
      limit: limit,
    );
  }
}
