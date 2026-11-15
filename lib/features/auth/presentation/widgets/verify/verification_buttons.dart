
import 'package:flutter/material.dart';

class VerificationButtons extends StatelessWidget {
  final bool isChecking;
  final bool isOtpComplete;
  final bool isResending;
  final int seconds;

  final VoidCallback onVerify;
  final VoidCallback onResend;

  const VerificationButtons({
    super.key,
    required this.isChecking,
    required this.isOtpComplete,
    required this.isResending,
    required this.seconds,
    required this.onVerify,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        // زر التأكيد
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: (isChecking || !isOtpComplete)
                ? null
                : onVerify,
            icon: isChecking
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onPrimary,
                    ),
                  )
                : const Icon(Icons.verified_outlined),
            label: Text(
              isChecking
                  ? 'جاري التحقق...'
                  : 'تأكيد الرمز',
            ),
          ),
        ),

        const SizedBox(height: 15),

        // إعادة إرسال الرمز
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: (isResending || seconds > 0)
                ? null
                : onResend,
            child: isResending
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                : Text(
                    seconds > 0
                        ? 'إعادة الإرسال بعد $seconds ثانية'
                        : 'إعادة إرسال رمز التحقق',
                  ),
          ),
        ),
      ],
    );
  }
}
