import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:playzone/features/auth/presentation/widgets/verify/otp_input_widget.dart';
import 'package:playzone/features/auth/presentation/widgets/verify/verification_buttons.dart';
import 'package:playzone/features/auth/presentation/widgets/verify/verification_email_card.dart';
import 'package:playzone/features/auth/presentation/widgets/verify/verification_footer.dart';
import 'package:playzone/features/auth/presentation/widgets/verify/verification_header.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:playzone/features/auth/presentation/blocs/bloc/login_bloc.dart';

import 'package:playzone/features/home/presentation/pages/home_page.dart';

class VerifyEmailPage extends StatefulWidget {
  final String email;

  const VerifyEmailPage({super.key, required this.email});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _supabase = Supabase.instance.client;

  static const int _otpLength = 6;

  final TextEditingController _otpController = TextEditingController();

  final FocusNode _otpFocusNode = FocusNode();

  bool _isChecking = false;
  bool _isResending = false;

  int _seconds = 0;

  Timer? _timer;

  // =========================================================
  // OTP Value
  // =========================================================

  String get _otpCode => _otpController.text;

  bool get _isOtpComplete => _otpCode.length == _otpLength;

  // =========================================================
  // OTP Changed
  // =========================================================

  void _onOtpChanged(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits != value) {
      _otpController.value = TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }

    setState(() {});

    if (_otpController.text.length == _otpLength && !_isChecking) {
      _checkVerification();
    }
  }

  // =========================================================
  // Verify OTP
  // =========================================================

  void _checkVerification() {
    if (_isChecking) return;

    if (!_isOtpComplete) {
      _showMessage('أدخل رمز التحقق المكون من 6 أرقام');
      return;
    }

    FocusScope.of(context).unfocus();

    context.read<LoginBloc>().add(
      VerifyCode(email: widget.email, token: _otpCode),
    );
  }

  // =========================================================
  // Clear OTP
  // =========================================================

  void _clearOtp() {
    _otpController.clear();

    if (mounted) {
      setState(() {});
      _otpFocusNode.requestFocus();
    }
  }
@override
void initState() {
  super.initState();

  // بدء العداد تلقائياً عند فتح صفحة التحقق
  _startTimer(duration: 120);
}
  // =========================================================
  // Resend OTP
  // =========================================================
Future<void> _resendEmail() async {
  if (_isResending || _seconds > 0) return;

  setState(() {
    _isResending = true;
  });

  try {
    await _supabase.auth.resend(
      type: OtpType.signup,
      email: widget.email,
    );

    if (!mounted) return;

    _clearOtp();

    _showMessage('تم إرسال رمز التحقق الجديد إلى بريدك الإلكتروني');

    _startTimer(duration: 60);

  } on AuthException catch (e) {
    if (!mounted) return;

    if (e.message.toLowerCase().contains('for security purposes')) {
      _startTimer(duration: 60);

      _showMessage('يرجى الانتظار دقيقتين قبل إعادة إرسال الرمز');
    } else {
      _showMessage(e.message);
    }
  } catch (e) {
    if (!mounted) return;

    _showMessage('تعذر إرسال رمز التحقق، حاول مرة أخرى');
  } finally {
    if (mounted) {
      setState(() {
        _isResending = false;
      });
    }
  }
}
  // =========================================================
  // Timer
  // =========================================================
void _startTimer({int duration = 120}) {
  _timer?.cancel();

  setState(() {
    _seconds = duration;
  });

  _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
    if (!mounted) {
      timer.cancel();
      return;
    }

    if (_seconds <= 1) {
      timer.cancel();
      setState(() {
        _seconds = 0;
      });
    } else {
      setState(() {
        _seconds--;
      });
    }
  });
}
  // =========================================================
  // Change Email
  // =========================================================

  Future<void> _changeEmail() async {
    await _supabase.auth.signOut();

    if (!mounted) return;

    Navigator.pop(context);
  }

  // =========================================================
  // Message
  // =========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message, textDirection: TextDirection.rtl)),
      );
  }

  // =========================================================
  // Bloc Listener
  // =========================================================

  Future<void> _handleBlocState(BuildContext context, LoginState state) async {
    if (state is VerifyCodeLoading) {
      if (!mounted) return;

      setState(() {
        _isChecking = true;
      });
    } else if (state is VerifyCodeLoaded) {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }

      _showMessage('تم تأكيد البريد الإلكتروني بنجاح');

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } else if (state is VerifyCodeNoInternet) {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }

      _showMessage('لا يوجد اتصال بالإنترنت');
    } else if (state is VerifyCodeError) {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
      _showMessage(state.message);
    }
  }

  // =========================================================
  // Dispose
  // =========================================================

  @override
  void dispose() {
    _timer?.cancel();

    _otpController.dispose();
    _otpFocusNode.dispose();

    super.dispose();
  }

  // =========================================================
  // Build
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: _handleBlocState,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    children: [
                      // Header
                      const VerificationHeader(),

                      const SizedBox(height: 20),

                      // Email
                      VerificationEmailCard(email: widget.email),

                      const SizedBox(height: 30),

                      // OTP
                      OtpInputWidget(
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        onChanged: _onOtpChanged,
                        enabled: !_isChecking,
                      ),

                      const SizedBox(height: 30),

                      // Buttons
                      VerificationButtons(
                        isChecking: _isChecking,
                        isOtpComplete: _isOtpComplete,
                        isResending: _isResending,
                        seconds: _seconds,
                        onVerify: _checkVerification,
                        onResend: _resendEmail,
                      ),

                      const SizedBox(height: 25),

                      // Footer
                      VerificationFooter(onChangeEmail: _changeEmail),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
