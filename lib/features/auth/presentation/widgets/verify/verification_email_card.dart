
import 'package:flutter/material.dart';

class VerificationEmailCard extends StatelessWidget {
  final String email;

  const VerificationEmailCard({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outline,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.email_outlined,
            color: colors.primary,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              email,
              textDirection: TextDirection.ltr,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
