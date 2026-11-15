
import 'package:flutter/material.dart';

class VerificationFooter extends StatelessWidget {
  final VoidCallback onChangeEmail;

  const VerificationFooter({
    super.key,
    required this.onChangeEmail,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        TextButton(
          onPressed: onChangeEmail,
          child: const Text(
            'استخدام بريد إلكتروني آخر',
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'لم تجد الرسالة؟ تحقق من مجلد البريد العشوائي (Spam)',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant.withOpacity(.65),
          ),
        ),
      ],
    );
  }
}
