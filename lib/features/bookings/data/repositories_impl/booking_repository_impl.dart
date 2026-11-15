import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:playzone/core/error/exception.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/core/network/network_info.dart';
import 'package:playzone/features/bookings/data/data_sources/booking_remote_data_source.dart';
import 'package:playzone/features/bookings/data/models/booking_model.dart';
import 'package:playzone/features/bookings/domain/entities/booked_slot_entity.dart';
import 'package:playzone/features/bookings/domain/entities/booking_entity.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  BookingRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failuer, List<BookedSlotEntity>>> getBookingsForDate({
    required String fieldId,
    required DateTime date,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      final slots = await remoteDataSource.getBookingsForDate(
        fieldId: fieldId,
        date: date,
      );

      final entities = slots
          .map(
            (slot) => BookedSlotEntity(
              startTime: slot.startTime,
              endTime: slot.endTime,
            ),
          )
          .toList();

      return Right(entities);
    } catch (e) {
      return Left(ServerFailuer(e.toString()));
    }
  }

  @override
  Future<Either<Failuer, List<BookingEntity>>> getUserBookings(
    String userId,
    String state, {
    required int page,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      final bookings = await remoteDataSource.getUserBookings(
        userId,
        state,
        page: page,
        limit: limit,
      );

      return Right(bookings);
    } catch (e) {
      return Left(ServerFailuer(e.toString()));
    }
  }

  @override
  Future<Either<Failuer, BookingEntity>> createBooking(
    BookingEntity booking,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      final bookingModel = BookingModel(
        id: booking.id,
        fieldId: booking.fieldId,
        userId: booking.userId,
        bookingDate: booking.bookingDate,
        startTime: booking.startTime,
        endTime: booking.endTime,
        price: booking.price,
        status: booking.status,
        fieldName: booking.fieldName,
        bookingCode: Random().nextInt(999999999).toString(),
        depositAmount: booking.depositAmount,
      );

      final createdBooking = await remoteDataSource.createBooking(bookingModel);

      return Right(createdBooking);
    } on InactiveFieldException {
      return const Left(
        ServerFailuer('عذرًا، هذا الملعب غير متاح للحجز حاليًا.'),
      );
    } on ServerException {
      return const Left(
        ServerFailuer('تعذر إنشاء الحجز. تحقق من البيانات وحاول مرة أخرى.'),
      );
    } catch (e) {
      return const Left(
        ServerFailuer('حدث خطأ غير متوقع أثناء الحجز. حاول مرة أخرى.'),
      );
    }
  }

  @override
  Future<Either<Failuer, Unit>> cancelBooking(String bookingId) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailuer());
    }

    try {
      await remoteDataSource.cancelBooking(bookingId);
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailuer(e.toString()));
    }
  }

}
