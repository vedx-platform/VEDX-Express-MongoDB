import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/text.dart';

/// Reusable VEDX branding component used at the top of authentication pages.
class AuthBranding extends StatelessWidget {
  const AuthBranding({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md + 4),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SvgPicture.asset(
            'assets/branding/symbols/vedx_symbol.svg',
            height: 56,
            width: 56,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SvgPicture.asset(
          'assets/branding/logos/vedx_logo_monochrome.svg',
          height: 32,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText.bodySmall(
          "One Nation. One Platform",
          color: Colors.white.withValues(alpha: 0.75),
          textAlign: TextAlign.center,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}
