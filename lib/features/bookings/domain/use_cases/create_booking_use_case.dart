import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';

class CreateBookingUseCase {
  final BookingRepository bookingRepository;

  CreateBookingUseCase({required this.bookingRepository});
  Future<Either<Failuer, BookingEntity>> call(BookingEntity booking) async {
    return await bookingRepository.createBooking(booking);
  }
}
