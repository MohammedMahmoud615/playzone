
import 'package:flutter/material.dart';

class ProfileIdentityWidget extends StatelessWidget {
  final String fullName;

  const ProfileIdentityWidget({
    super.key,
    required this.fullName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.primary,
              width: 2,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/images.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.person,
                  size: 55,
                  color: colors.onSurfaceVariant,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'عضو في كلاسيكو',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
