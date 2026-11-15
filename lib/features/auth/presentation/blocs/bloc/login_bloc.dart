import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/core/error/failuer.dart';
import 'package:playzone/features/auth/domain/entities/login_entity.dart';
import 'package:playzone/features/auth/domain/entities/register_entuty.dart';
import 'package:playzone/features/auth/domain/use_cases/add_registe_use_case.dart';
import 'package:playzone/features/auth/domain/use_cases/login_user_case.dart';
import 'package:playzone/features/auth/domain/use_cases/verify_code_use_case.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUserCase loginUseCase;
  final AddRegisteUseCase addRegisteUseCase;
  final VerifycodeUseCase verifyCodeUseCase;

  LoginBloc({
    required this.loginUseCase,
    required this.addRegisteUseCase,
    required this.verifyCodeUseCase,
  }) : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<Register>(_onRegister);
    on<VerifyCode>(_onVerifyCode);
  }

  // =========================
  // تسجيل الدخول
  // =========================

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());

    final result = await loginUseCase.login(event.login);

    result.fold(
      (failure) {
        if (failure is OfflineFailuer) {
          emit(LoginNoInternet());
        } else {
          emit(
            LoginError(
              message: failure.message,
            ),
          );
        }
      },
      (_) {
        emit(LoginLoaded());
      },
    );
  }

  // =========================
  // إنشاء الحساب
  // =========================

  Future<void> _onRegister(
    Register event,
    Emitter<LoginState> emit,
  ) async {
    emit(RegisterLoading());

    final result = await addRegisteUseCase(
      event.register,
    );

    result.fold(
      (failure) {
        if (failure is OfflineFailuer) {
          emit(RegisterNoInternet());
        } else {
          emit(
            RegisterError(
              message: failure.message,
            ),
          );
        }
      },
      (_) {
        emit(RegisterLoaded());
      },
    );
  }

  // =========================
  // التحقق من رمز البريد
  // =========================

  Future<void> _onVerifyCode(
    VerifyCode event,
    Emitter<LoginState> emit,
  ) async {
    emit(VerifyCodeLoading());

    final result = await verifyCodeUseCase(
      email: event.email,
      token: event.token,
    );

    result.fold(
      (failure) {
        if (failure is OfflineFailuer) {
          emit(VerifyCodeNoInternet());
        } else {
          emit(
            VerifyCodeError(
              message: failure.message,
            ),
          );
        }
      },
      (_) {
        emit(VerifyCodeLoaded());
      },
    );
  }
}