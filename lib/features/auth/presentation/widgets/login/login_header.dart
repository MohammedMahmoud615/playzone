import 'package:flutter/material.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Stack(
          children: [Image.asset('assets/images/images.png',width: 100,height: 100,)
          ],
        ),

        const SizedBox(height: 28),

        // Title
        Text(
          'مرحبا بك في ملعب كلاسيكو',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'سجّل الدخول واحجز ملعبك من بيتك',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            // ignore: deprecated_member_use
            color: theme.colorScheme.onSurface.withOpacity(0.65),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
