import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

/// Decorative background shapes and gradient for authentication pages.
class AuthBackgroundShapes extends StatelessWidget {
  const AuthBackgroundShapes({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    const white = Colors.white;

    return Stack(
      children: [
        // Rich gradient background
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primary,
                  primary.withValues(alpha: 0.88),
                  primary.withValues(alpha: 0.96),
                ],
              ),
            ),
          ),
        ),
        // Top-right glowing radial blob
        Positioned(
          top: -100,
          right: -100,
          child: _RadialGlow(size: 320, color: white.withValues(alpha: 0.14)),
        ),
        // Top-right crisp ring
        Positioned(
          top: -50,
          right: -50,
          child: _Ring(
            size: 220,
            borderColor: white.withValues(alpha: 0.15),
            borderWidth: 1.5,
          ),
        ),
        // Bottom-left radial glow
        Positioned(
          bottom: -120,
          left: -100,
          child: _RadialGlow(size: 360, color: white.withValues(alpha: 0.12)),
        ),
        // Mid-left rotated glass accent
        Positioned(
          top: 140,
          left: -50,
          child: Transform.rotate(
            angle: 0.45,
            child: _RoundedAccent(
              size: 160,
              radius: 40,
              fillColor: white.withValues(alpha: 0.05),
              borderColor: white.withValues(alpha: 0.12),
            ),
          ),
        ),
        // Mid-right rotated ring
        Positioned(
          bottom: 160,
          right: -40,
          child: Transform.rotate(
            angle: -0.35,
            child: _RoundedAccent(
              size: 140,
              radius: 32,
              borderColor: white.withValues(alpha: 0.14),
              borderWidth: 2,
            ),
          ),
        ),
        // Floating accent dots
        Positioned(
          top: 100,
          left: 45,
          child: _Dot(size: 10, color: white.withValues(alpha: 0.25)),
        ),
        Positioned(
          bottom: 140,
          right: 70,
          child: _Dot(size: 14, color: white.withValues(alpha: 0.2)),
        ),
      ],
    );
  }
}

class _RadialGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _RadialGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final Color borderColor;
  final double borderWidth;

  const _Ring({
    required this.size,
    required this.borderColor,
    required this.borderWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
    );
  }
}

class _RoundedAccent extends StatelessWidget {
  final double size;
  final double radius;
  final Color? fillColor;
  final Color? borderColor;
  final double borderWidth;

  const _RoundedAccent({
    required this.size,
    required this.radius,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: fillColor,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final double size;
  final Color color;

  const _Dot({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
