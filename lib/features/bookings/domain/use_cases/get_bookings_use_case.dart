import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';

class GetBookingsUseCase {
  final BookingRepository bookingRepository;

  GetBookingsUseCase({required this.bookingRepository});

  Future<Either<Failuer, List<BookedSlotEntity>>> call({
    required String fieldId,
    required DateTime date,
  }) async {
    return await bookingRepository.getBookingsForDate(
      fieldId: fieldId,
      date: date,
    );
  }
}
