import 'package:get_it/get_it.dart';
import 'package:playzone/core/network/network_info.dart';

import 'package:playzone/features/auth/data/data_sources/login_data_source.dart';
import 'package:playzone/features/auth/data/repositories_impl/login_repository_impl.dart';
import 'package:playzone/features/auth/domain/repositories/login_reopsitory.dart';
import 'package:playzone/features/auth/domain/use_cases/add_registe_use_case.dart';
import 'package:playzone/features/auth/domain/use_cases/login_user_case.dart';
import 'package:playzone/features/auth/domain/use_cases/verify_code_use_case.dart';
import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';
import 'package:playzone/features/bookings/data/data_sources/booking_remote_data_source.dart';
import 'package:playzone/features/bookings/data/repositories_impl/booking_repository_impl.dart';
import 'package:playzone/features/bookings/domain/repositories/booking_repository.dart';
import 'package:playzone/features/bookings/domain/use_cases/cancel_booking_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/create_booking_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/get_bookings_use_case.dart';
import 'package:playzone/features/bookings/domain/use_cases/get_user_bookings_use_case.dart';
import 'package:playzone/features/bookings/presentation/blocs/bloc/booking_bloc.dart';
import 'package:playzone/features/football_stages/data/data_sources/football_stages_remote_data_source.dart';
import 'package:playzone/features/football_stages/data/repositories_impl/football_stages_repository_impl.dart';
import 'package:playzone/features/football_stages/domain/repositories/football_stages_repository.dart';
import 'package:playzone/features/football_stages/domain/use_cases/get_football_stages_progress_usecase.dart';
import 'package:playzone/features/football_stages/presentation/blocs/bloc/football_stages_bloc.dart';

import 'package:playzone/features/home/data/data_sources/field_data_source.dart';
import 'package:playzone/features/home/data/repositories_impl/field_reopsitory_impl.dart';
import 'package:playzone/features/home/domain/repositories/field_repository.dart';
import 'package:playzone/features/home/domain/use_cases/get_all_field_use_case.dart';
import 'package:playzone/features/home/domain/use_cases/get_field_by_id_use_case.dart';
import 'package:playzone/features/home/presentation/blocs/bloc/field_bloc.dart';
import 'package:playzone/features/notifications/data/data_sources/notification_remote_data_source.dart';
import 'package:playzone/features/notifications/data/repositories_impl/notification_repository_impl.dart';
import 'package:playzone/features/notifications/domain/repositories/notification_repository.dart';
import 'package:playzone/features/notifications/presentation/blocs/bloc/notification_bloc.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // =========================
  // External
  // =========================

  sl.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
  );

  // =========================
  // Network
  // =========================

  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfo(),
  );

  // =========================
  // Field - Data Source
  // =========================

  sl.registerLazySingleton<FieldDataSource>(
    () => FieldDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );

    sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSource(
      supabase: sl<SupabaseClient>(),
    ),
  );

  // =========================
  // Auth - Data Source
  // =========================

  sl.registerLazySingleton<LoginDataSource>(
    () => LoginDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );

  sl.registerLazySingleton<BookingRemoteDataSource>(
    () => BookingRemoteDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );
  sl.registerLazySingleton<FootballStagesRemoteDataSource>(
    () => FootballStagesRemoteDataSourceImpl(
      supabase: sl<SupabaseClient>(),
    ),
  );

  // =========================
  // Repositories
  // =========================

  sl.registerLazySingleton<FieldRepository>(
    () => FieldRepositoryImpl(
      fieldDataSource: sl<FieldDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

    sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()
    
    ),
  );

  sl.registerLazySingleton<BookingRepository>(
    () => BookingRepositoryImpl(
      remoteDataSource: sl<BookingRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton<LoginRepository>(
    () => LoginRepositoryImpl(
      loginDataSource: sl<LoginDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton<FootballStagesRepository>(
    () => FootballStagesRepositoryImpl(remoteDataSource: sl()
    
    ),
  );

  // =========================
  // Use Cases
  // =========================

  sl.registerLazySingleton<GetAllFieldUseCase>(
    () => GetAllFieldUseCase(
      fieldRepository: sl<FieldRepository>(),
    ),
  );

  sl.registerLazySingleton<GetBookingsUseCase>(
    () => GetBookingsUseCase(
      bookingRepository: sl<BookingRepository>(),
    ),
  );
    sl.registerLazySingleton<GetFieldByIdUseCase>(
    () => GetFieldByIdUseCase(
     fieldRepository: sl(),
    ),
  );

  sl.registerLazySingleton<GetUserBookingsUseCase>(
    () => GetUserBookingsUseCase(
      bookingRepository: sl<BookingRepository>(),
    ),
  );

  sl.registerLazySingleton<CreateBookingUseCase>(
    () => CreateBookingUseCase(
      bookingRepository: sl<BookingRepository>(),
    ),
  );

  sl.registerLazySingleton<CancelBookingUseCase>(
    () => CancelBookingUseCase(
      bookingRepository: sl<BookingRepository>(),
    ),
  );

  sl.registerLazySingleton<LoginUserCase>(
    () => LoginUserCase(
      loginReopsitory: sl<LoginRepository>(),
    ),
  );

  sl.registerLazySingleton<VerifycodeUseCase>(
    () => VerifycodeUseCase(
      loginRepository: sl<LoginRepository>(),
    ),
  );

  sl.registerLazySingleton<AddRegisteUseCase>(
    () => AddRegisteUseCase(
      loginRepository: sl(),
    ),
  );
  
  sl.registerLazySingleton<GetFootballStagesProgressUseCase>(
    () => GetFootballStagesProgressUseCase(
       sl(),
    ),
  );

  // =========================
  // BLoCs
  // =========================

  sl.registerFactory<LoginBloc>(
    () => LoginBloc(
      loginUseCase: sl(),
      addRegisteUseCase: sl(),
      verifyCodeUseCase: sl(),
    ),
  );

  sl.registerFactory<FieldBloc>(
    () => FieldBloc(
      getAllFields: sl<GetAllFieldUseCase>(), getFieldByIdUseCase: sl(),
    ),
  );

  sl.registerFactory<BookingBloc>(
    () => BookingBloc(
      getBookingsForDate: sl<GetBookingsUseCase>(),
      createBooking: sl<CreateBookingUseCase>(),
      getUserBookings: sl<GetUserBookingsUseCase>(),
      cancelBooking: sl<CancelBookingUseCase>(),
    ),
  );
  sl.registerFactory<NotificationBloc>(
    () => NotificationBloc(repository: sl()
  
    ),
  );
  
  sl.registerFactory<FootballStagesBloc>(
    () => FootballStagesBloc(getProgressUseCase: sl())
  );
}