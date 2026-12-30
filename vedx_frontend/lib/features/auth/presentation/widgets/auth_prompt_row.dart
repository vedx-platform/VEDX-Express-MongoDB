import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/shared/components/text.dart';

/// Reusable prompt row for switching between auth actions (e.g. Login <-> Register).
class AuthPromptRow extends StatelessWidget {
  final String promptText;
  final String actionText;
  final VoidCallback onTap;

  const AuthPromptRow({
    super.key,
    required this.promptText,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppText.bodyMedium(
          promptText,
          color: AppColors.onSurfaceVariant(context),
          fontSize: 13,
        ),
        GestureDetector(
          onTap: onTap,
          child: AppText.bodyMedium(
            actionText,
            fontWeight: FontWeight.bold,
            color: AppColors.primary(context),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
