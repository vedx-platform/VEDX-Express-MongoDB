import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/text.dart';

/// Reusable "Powered by VEDX" footer component for authentication pages.
class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg, top: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText.bodySmall(
            "Powered by",
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
          const SizedBox(width: AppSpacing.xs),
          SvgPicture.asset(
            'assets/branding/logos/vedx_logo_monochrome.svg',
            height: 18,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}
