import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  // ── Controllers ──────────────────────────────────────────────────────────
  late final AnimationController _masterController;
  late final AnimationController _pulseController;
  late final AnimationController _orbController;
  late final AnimationController _dotsController;
  late final AnimationController _shimmerController;

  // ── Master entrance animations ────────────────────────────────────────────
  late final Animation<double> _bgFadeIn;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoGlow;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _bottomBarOpacity;
  late final Animation<double> _bottomBarSlide;

  // ── Idle / ambient animations ─────────────────────────────────────────────
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;
  late final Animation<double> _orbRotation;
  late final Animation<double> _shimmerPosition;

  @override
  void initState() {
    super.initState();

    // ── Master: drives entrance sequence (3 s total) ──────────────────────
    _masterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _bgFadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.10, 0.45, curve: Curves.easeOut),
      ),
    );

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.10, 0.50, curve: Curves.elasticOut),
      ),
    );

    _logoGlow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.35, 0.65, curve: Curves.easeOut),
      ),
    );

    _taglineSlide = Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _masterController,
            curve: const Interval(0.42, 0.72, curve: Curves.easeOutCubic),
          ),
        );

    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.42, 0.68, curve: Curves.easeOut),
      ),
    );

    _bottomBarSlide = Tween<double>(begin: 24.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.60, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _bottomBarOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _masterController,
        curve: const Interval(0.60, 0.82, curve: Curves.easeOut),
      ),
    );

    // ── Pulse: gentle heartbeat after entrance ────────────────────────────
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _pulseScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseOpacity = Tween<double>(begin: 0.20, end: 0.55).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // ── Orbs: continuous slow rotation ───────────────────────────────────
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _orbRotation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _orbController, curve: Curves.linear));

    // ── Dots: loading indicator cycling ──────────────────────────────────
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // ── Shimmer: card shine sweep ─────────────────────────────────────────
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(min: 0, max: 1);

    _shimmerPosition = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Start entrance then hand off to pulse
    _masterController.forward().then((_) {
      if (mounted) _pulseController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _masterController.dispose();
    _pulseController.dispose();
    _orbController.dispose();
    _dotsController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutral900,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _masterController,
          _pulseController,
          _orbController,
          _dotsController,
          _shimmerController,
        ]),
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // ── 1. Rich radial gradient background ───────────────────
              Opacity(
                opacity: _bgFadeIn.value,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.0, -0.35),
                      radius: 1.4,
                      colors: [
                        Color(0xFF112244),
                        Color(0xFF0A1628),
                        AppColors.neutral900,
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),

              // ── 2. Ambient rotating orbs ─────────────────────────────
              _buildOrbs(),

              // ── 3. Subtle dot-grid texture ───────────────────────────
              Opacity(
                opacity: 0.035 * _bgFadeIn.value,
                child: CustomPaint(painter: _DotGridPainter()),
              ),

              // ── 4. Centre content: logo + wordmark + tagline ─────────
              Center(child: _buildCentreContent()),

              // ── 5. Bottom: loading bar + status ─────────────────────
              Positioned(
                left: 40,
                right: 40,
                bottom: 72,
                child: Opacity(
                  opacity: _bottomBarOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _bottomBarSlide.value),
                    child: _buildBottomLoader(),
                  ),
                ),
              ),

              // ── 6. Version badge (top-right) ─────────────────────────
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 20,
                child: Opacity(
                  opacity: _bottomBarOpacity.value * 0.5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary500.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary500.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: AppText.labelSmall(
                      'v1.0.0',
                      color: AppColors.primary300,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Orbs layer ─────────────────────────────────────────────────────────────
  Widget _buildOrbs() {
    final angle = _orbRotation.value;
    final glowAlpha = _logoGlow.value * 0.18;
    final glowAlpha2 = _logoGlow.value * 0.12;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cx = constraints.maxWidth / 2;
        final cy = constraints.maxHeight / 2;
        const r = 220.0;

        final x1 = cx + r * math.cos(angle);
        final y1 = cy + r * math.sin(angle) * 0.4;
        final x2 = cx + r * math.cos(angle + math.pi);
        final y2 = cy + r * math.sin(angle + math.pi) * 0.4;
        final x3 = cx + (r * 0.6) * math.cos(angle + math.pi / 2);
        final y3 = cy + (r * 0.6) * math.sin(angle + math.pi / 2) * 0.4;

        return Stack(
          children: [
            _orb(x1, y1, 260, AppColors.primary500, glowAlpha),
            _orb(x2, y2, 200, const Color(0xFF0048CC), glowAlpha),
            _orb(x3, y3, 140, AppColors.primary300, glowAlpha2),
          ],
        );
      },
    );
  }

  Widget _orb(double cx, double cy, double size, Color color, double alpha) {
    return Positioned(
      left: cx - size / 2,
      top: cy - size / 2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  // ── Centre content ──────────────────────────────────────────────────────────
  Widget _buildCentreContent() {
    final isPulsing = _pulseController.isAnimating;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo with layered glow rings + scale
        Transform.scale(
          scale: _logoScale.value * (isPulsing ? _pulseScale.value : 1.0),
          child: Opacity(
            opacity: _logoOpacity.value,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow ring
                Container(
                  width: 192,
                  height: 192,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary500.withValues(
                          alpha:
                              _logoGlow.value *
                              (isPulsing ? _pulseOpacity.value : 0.28),
                        ),
                        AppColors.primary500.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                // Mid ring border
                Container(
                  width: 152,
                  height: 152,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary500.withValues(
                        alpha: _logoGlow.value * 0.18,
                      ),
                      width: 1,
                    ),
                  ),
                ),
                // Logo card — premium frosted white disc with shimmer
                ClipOval(
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          const Color(0xFFF0F6FF), // very faint blue tint
                        ],
                      ),
                      boxShadow: [
                        // Primary-tinted outer glow
                        BoxShadow(
                          color: AppColors.primary400.withValues(
                            alpha: _logoGlow.value * 0.45,
                          ),
                          blurRadius: 48,
                          spreadRadius: 6,
                        ),
                        // Soft ambient shadow beneath
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 24,
                          spreadRadius: -2,
                          offset: const Offset(0, 8),
                        ),
                        // Inner highlight illusion
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.9),
                          blurRadius: 0,
                          spreadRadius: -1,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Logo image
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Image.asset(
                            'assets/branding/splash/splash_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Animated shimmer sweep overlay
                        Positioned.fill(
                          child: ClipOval(
                            child: Transform.translate(
                              offset: Offset(
                                _shimmerPosition.value * 112,
                                -30,
                              ),
                              child: Transform.rotate(
                                angle: -math.pi / 5,
                                child: Container(
                                  width: 48,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withValues(alpha: 0),
                                        Colors.white.withValues(alpha: 0.55),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Thin primary-tinted border ring around card
                IgnorePointer(
                  child: Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary400.withValues(
                          alpha: _logoGlow.value * 0.35,
                        ),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Wordmark SVG with subtle luminous glow halo
        Opacity(
          opacity: _taglineOpacity.value,
          child: SlideTransition(
            position: _taglineSlide,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glow halo behind wordmark
                Container(
                  height: 42,
                  width: 200,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary500.withValues(
                          alpha: _logoGlow.value * 0.18,
                        ),
                        AppColors.primary500.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                SvgPicture.asset(
                  'assets/branding/logos/vedx_logo_monochrome.svg',
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Tagline with decorative lines
        Opacity(
          opacity: _taglineOpacity.value * 0.85,
          child: SlideTransition(
            position: _taglineSlide,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dividerLine(reversed: true),
                const SizedBox(width: 12),
                AppText.labelMedium(
                  'Empowering Academic Excellence',
                  color: AppColors.primary300,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(width: 12),
                _dividerLine(reversed: false),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dividerLine({required bool reversed}) {
    return Container(
      width: 40,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: reversed
              ? [
                  AppColors.primary300.withValues(alpha: 0.75),
                  AppColors.primary500.withValues(alpha: 0),
                ]
              : [
                  AppColors.primary500.withValues(alpha: 0),
                  AppColors.primary300.withValues(alpha: 0.75),
                ],
        ),
      ),
    );
  }

  // ── Bottom loader ───────────────────────────────────────────────────────────
  Widget _buildBottomLoader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animated loading dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, _buildDot),
        ),
        const SizedBox(height: 20),

        // Slim progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.neutral700,
              borderRadius: BorderRadius.circular(8),
            ),
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primary400.withValues(alpha: 0.9),
              ),
              minHeight: 2,
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Status label
        AppText.labelSmall(
          'Initializing secure session...',
          color: AppColors.neutral400,
          letterSpacing: 0.8,
        ),
      ],
    );
  }

  Widget _buildDot(int index) {
    final phase = index / 3.0;
    final progress = (_dotsController.value + phase) % 1.0;

    final bounce = progress < 0.5
        ? Curves.easeOutCubic.transform(progress * 2)
        : Curves.easeInCubic.transform(1.0 - (progress - 0.5) * 2);
    final yOffset = -8.0 * bounce;
    final dotOpacity = 0.35 + 0.65 * bounce;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Transform.translate(
        offset: Offset(0, yOffset),
        child: Opacity(
          opacity: dotOpacity,
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary400,
              boxShadow: [
                if (bounce > 0.5)
                  BoxShadow(
                    color: AppColors.primary500.withValues(alpha: 0.6),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Background dot-grid painter ─────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;

    const spacing = 36.0;
    const dotRadius = 0.8;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
