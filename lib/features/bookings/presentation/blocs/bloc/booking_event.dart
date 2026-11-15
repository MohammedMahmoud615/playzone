
import 'package:equatable/equatable.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class GetBookingsForDateEvent extends BookingEvent {
  final String fieldId;
  final DateTime date;

  const GetBookingsForDateEvent({
    required this.fieldId,
    required this.date,
  });

  @override
  List<Object?> get props => [fieldId, date];
}

class GetUserBookingsEvent extends BookingEvent {
  final String userId;
  final String state;

  const GetUserBookingsEvent({
    required this.userId,
    required this.state,
  });

  @override
  List<Object?> get props => [userId, state];
}

// تحميل المزيد من حجوزات المستخدم
class LoadMoreUserBookingsEvent extends BookingEvent {
  const LoadMoreUserBookingsEvent();
}

class CreateBookingEvent extends BookingEvent {
  final BookingEntity booking;

  const CreateBookingEvent({required this.booking});

  @override
  List<Object?> get props => [booking];
}

class CancelBookingEvent extends BookingEvent {
  final String bookingId;

  const CancelBookingEvent({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}
