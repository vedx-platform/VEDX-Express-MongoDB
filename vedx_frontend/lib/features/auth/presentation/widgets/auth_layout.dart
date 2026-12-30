import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/auth/presentation/widgets/auth_background_shapes.dart';
import 'package:vedx_frontend/features/auth/presentation/widgets/auth_branding.dart';
import 'package:vedx_frontend/features/auth/presentation/widgets/auth_footer.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';

/// Standard page layout wrapper for authentication flows (Login, Register, etc.).
class AuthLayout extends StatelessWidget {
  final VoidCallback onBack;
  final Widget card;

  const AuthLayout({super.key, required this.onBack, required this.card});

  void _handlePop(bool didPop, Object? result) {
    if (didPop) return;
    onBack();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handlePop,
      child: AppScaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            const Positioned.fill(child: AuthBackgroundShapes()),
            Positioned.fill(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(height: AppSpacing.sm),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AuthBranding(),
                              const SizedBox(height: AppSpacing.xl),
                              card,
                            ],
                          ),
                          const AuthFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.lg,
              left: AppSpacing.lg,
              child: SafeArea(
                child: Semantics(
                  button: true,
                  label: 'Go back',
                  child: GestureDetector(
                    onTap: onBack,
                    child: const GlassContainer(
                      padding: EdgeInsets.all(AppSpacing.sm + 2),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
