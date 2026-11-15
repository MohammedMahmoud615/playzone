import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';

class CancelBookingUseCase {
  final BookingRepository bookingRepository;

  CancelBookingUseCase({required this.bookingRepository});

  Future<Either<Failuer, Unit>> call(String bookingId) async {
    return await bookingRepository.cancelBooking(bookingId);
  }
}
