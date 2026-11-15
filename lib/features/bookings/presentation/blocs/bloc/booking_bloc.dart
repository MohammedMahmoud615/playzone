
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/bookings/domain/use_cases/cancel_booking_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/create_booking_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/get_bookings_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/get_user_bookings_use_case.dart';

import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final GetBookingsUseCase getBookingsForDate;
  final CreateBookingUseCase createBooking;
  final GetUserBookingsUseCase getUserBookings;
  final CancelBookingUseCase cancelBooking;

  static const int pageSize = 10;

  int currentPage = 0;
  bool hasMore = true;

  String? currentUserId;
  String? currentBookingState;

  bool isLoadingMore = false;

  BookingBloc({
    required this.getBookingsForDate,
    required this.createBooking,
    required this.getUserBookings,
    required this.cancelBooking,
  }) : super(BookingInitial()) {
    on<GetBookingsForDateEvent>(_onGetBookingsForDate);
    on<GetUserBookingsEvent>(_onGetUserBookings);
    on<LoadMoreUserBookingsEvent>(_onLoadMoreUserBookings);
    on<CreateBookingEvent>(_onCreateBooking);
    on<CancelBookingEvent>(_onCancelBooking);
  }

  Future<void> _onGetBookingsForDate(
    GetBookingsForDateEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());

    final result = await getBookingsForDate(
      fieldId: event.fieldId,
      date: event.date,
    );

    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (bookedSlots) => emit(BookingsLoaded(bookings: bookedSlots)),
    );
  }

  Future<void> _onGetUserBookings(
    GetUserBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    currentUserId = event.userId;
    currentBookingState = event.state;

    currentPage = 0;
    hasMore = true;

    emit(BookingLoading());

    final result = await getUserBookings(
      event.userId,
      event.state,
      page: currentPage,
      limit: pageSize,
    );

    result.fold(
      (failure) {
        emit(BookingError(message: failure.message));
      },
      (bookings) {
        hasMore = bookings.length == pageSize;

        emit(
          UserBookingsLoaded(
            bookings: bookings,
            hasMore: hasMore,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMoreUserBookings(
    LoadMoreUserBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    if (isLoadingMore || !hasMore) return;

    if (currentUserId == null || currentBookingState == null) return;

    final currentState = state;

    if (currentState is! UserBookingsLoaded) return;

    isLoadingMore = true;

    emit(
      UserBookingsLoaded(
        bookings: currentState.bookings,
        hasMore: hasMore,
        isLoadingMore: true,
      ),
    );

    final nextPage = currentPage + 1;

    final result = await getUserBookings(
      currentUserId!,
      currentBookingState!,
      page: nextPage,
      limit: pageSize,
    );

    result.fold(
      (failure) {
        isLoadingMore = false;

        emit(
          BookingError(message: failure.message),
        );
      },
      (newBookings) {
        currentPage = nextPage;
        hasMore = newBookings.length == pageSize;
        isLoadingMore = false;

        emit(
          UserBookingsLoaded(
            bookings: [
              ...currentState.bookings,
              ...newBookings,
            ],
            hasMore: hasMore,
          ),
        );
      },
    );
  }

  Future<void> _onCreateBooking(
    CreateBookingEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());

    final result = await createBooking(event.booking);

    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (booking) => emit(BookingCreatedSuccess(booking: booking)),
    );
  }

  Future<void> _onCancelBooking(
    CancelBookingEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(BookingLoading());

    final result = await cancelBooking(event.bookingId);

    result.fold(
      (failure) => emit(BookingError(message: failure.message)),
      (_) => emit(
        BookingCancelledSuccess(bookingId: event.bookingId),
      ),
    );
  }
}
