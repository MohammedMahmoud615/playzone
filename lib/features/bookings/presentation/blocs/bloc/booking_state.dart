
import 'package:equatable/equatable.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingsLoaded extends BookingState {
  final List<BookedSlotEntity> bookings;

  const BookingsLoaded({
    required this.bookings,
  });

  @override
  List<Object?> get props => [bookings];
}

class UserBookingsLoaded extends BookingState {
  final List<BookingEntity> bookings;
  final bool hasMore;
  final bool isLoadingMore;

  const UserBookingsLoaded({
    required this.bookings,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
        bookings,
        hasMore,
        isLoadingMore,
      ];
}

class BookingCreatedSuccess extends BookingState {
  final BookingEntity booking;

  const BookingCreatedSuccess({
    required this.booking,
  });

  @override
  List<Object?> get props => [booking];
}

class BookingCancelledSuccess extends BookingState {
  final String bookingId;

  const BookingCancelledSuccess({
    required this.bookingId,
  });

  @override
  List<Object?> get props => [bookingId];
}

class BookingError extends BookingState {
  final String message;

  const BookingError({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}
