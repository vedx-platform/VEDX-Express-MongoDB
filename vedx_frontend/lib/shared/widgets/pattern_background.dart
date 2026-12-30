import 'dart:math';

import 'package:flutter/material.dart';

enum PatternType {
  dotGrid,
  squareGrid,
  crossGrid,
  diagonalLines,
  hexagonGrid,
  isometricCubes,
  waveLines,
  topographicLines,
  plusGrid,
  // ── NEW non-symmetric patterns ──
  scatteredDots,
  randomCrosses,
  flowField,
  bubbleCluster,
  circuitBoard,
  bokeh,
  dashStrokes,
  confettiLines,
  fingerprint,
  crackedGlass,
  constellation,
  rainStreaks,
  mossSpots,
  wovenFibers,
  headerStrokes,

  //AppBar

  // ── AppBar-optimized set ──
  auroraVeil,
  diagonalMesh,
  particleDrift,
  cometTrails,
  silkFolds,
  lightningVeins,
  duneRidges,
  soundWave,
  mosaicShards,
  auroraRibbons,
  featherBarbs,
  starField,
  rippleInterference,
}

class AppPatternBackground extends StatelessWidget {
  const AppPatternBackground({
    super.key,
    required this.pattern,
    required this.child,
    this.color = Colors.white24,
    this.spacing = 24,
  });

  final PatternType pattern;
  final Widget child;
  final Color color;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PatternPainter(pattern: pattern, color: color, spacing: spacing),
      child: child,
    );
  }
}

class PatternPainter extends CustomPainter {
  final PatternType pattern;
  final Color color;
  final double spacing;

  PatternPainter({
    required this.pattern,
    required this.color,
    required this.spacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (pattern) {
      case PatternType.dotGrid:
        _drawDots(canvas, size);
        break;

      case PatternType.squareGrid:
        _drawSquareGrid(canvas, size);
        break;

      case PatternType.crossGrid:
        _drawCrossGrid(canvas, size);
        break;

      case PatternType.diagonalLines:
        _drawDiagonal(canvas, size);
        break;

      case PatternType.hexagonGrid:
        _drawHexagons(canvas, size);
        break;

      case PatternType.isometricCubes:
        _drawIsometric(canvas, size);
        break;

      case PatternType.waveLines:
        _drawWaves(canvas, size);
        break;

      case PatternType.topographicLines:
        _drawTopo(canvas, size);
        break;

      case PatternType.plusGrid:
        _drawPlus(canvas, size);
        break;

      case PatternType.scatteredDots:
        _drawScatteredDots(canvas, size);
        break;
      case PatternType.randomCrosses:
        _drawRandomCrosses(canvas, size);
        break;
      case PatternType.flowField:
        _drawFlowField(canvas, size);
        break;
      case PatternType.bubbleCluster:
        _drawBubbleCluster(canvas, size);
        break;
      case PatternType.circuitBoard:
        _drawCircuitBoard(canvas, size);
        break;
      case PatternType.bokeh:
        _drawBokeh(canvas, size);
        break;
      case PatternType.dashStrokes:
        _drawDashStrokes(canvas, size);
        break;
      case PatternType.confettiLines:
        _drawConfettiLines(canvas, size);
        break;
      case PatternType.fingerprint:
        _drawFingerprint(canvas, size);
        break;
      case PatternType.crackedGlass:
        _drawCrackedGlass(canvas, size);
        break;
      case PatternType.constellation:
        _drawConstellation(canvas, size);
        break;
      case PatternType.rainStreaks:
        _drawRainStreaks(canvas, size);
        break;
      case PatternType.mossSpots:
        _drawMossSpots(canvas, size);
        break;
      case PatternType.wovenFibers:
        _drawWovenFibers(canvas, size);
        break;
      case PatternType.headerStrokes:
        _drawHeaderStrokes(canvas, size);
        break;

      case PatternType.auroraVeil:
        _drawAuroraVeil(canvas, size);
        break;
      case PatternType.diagonalMesh:
        _drawDiagonalMesh(canvas, size);
        break;
      case PatternType.particleDrift:
        _drawParticleDrift(canvas, size);
        break;
      case PatternType.cometTrails:
        _drawCometTrails(canvas, size);
        break;
      case PatternType.silkFolds:
        _drawSilkFolds(canvas, size);
        break;
      case PatternType.lightningVeins:
        _drawLightningVeins(canvas, size);
        break;
      case PatternType.duneRidges:
        _drawDuneRidges(canvas, size);
        break;
      case PatternType.soundWave:
        _drawSoundWave(canvas, size);
        break;
      case PatternType.mosaicShards:
        _drawMosaicShards(canvas, size);
        break;
      case PatternType.auroraRibbons:
        _drawAuroraRibbons(canvas, size);
        break;
      case PatternType.featherBarbs:
        _drawFeatherBarbs(canvas, size);
        break;
      case PatternType.starField:
        _drawStarField(canvas, size);
        break;
      case PatternType.rippleInterference:
        _drawRippleInterference(canvas, size);
        break;
    }
  }

  void _drawDots(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }

  void _drawSquareGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawCrossGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        final crossSize = spacing * 0.3;
        canvas.drawLine(
          Offset(x - crossSize, y),
          Offset(x + crossSize, y),
          paint,
        );
        canvas.drawLine(
          Offset(x, y - crossSize),
          Offset(x, y + crossSize),
          paint,
        );
      }
    }
  }

  void _drawDiagonal(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Diagonal lines going from top-left to bottom-right
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
    }

    // Diagonal lines going from bottom-left to top-right
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  void _drawHexagons(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final hexWidth = spacing;
    final hexHeight = spacing * 0.6; // sqrt(3)/2

    for (double row = 0; row * hexHeight < size.height + hexHeight; row++) {
      for (double col = 0; col * hexWidth < size.width + hexWidth; col++) {
        final x = col * hexWidth + (row % 2) * hexWidth / 2;
        final y = row * hexHeight;

        final path = Path();
        for (int i = 0; i < 6; i++) {
          final angle = i * 60 * 3.14159 / 180;
          final px = x + hexWidth / 2 * 0.6 * cos(angle);
          final py = y + hexHeight * 0.6 * sin(angle);
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawIsometric(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final cubeSize = spacing;

    for (double x = 0; x < size.width + cubeSize; x += cubeSize) {
      for (double y = 0; y < size.height + cubeSize; y += cubeSize * 0.5) {
        final offsetX = x + (y / (cubeSize * 0.5) % 2) * cubeSize * 0.5;
        final offsetY = y;

        // Top face
        canvas.drawLine(
          Offset(offsetX, offsetY),
          Offset(offsetX + cubeSize * 0.5, offsetY - cubeSize * 0.5),
          paint,
        );
        canvas.drawLine(
          Offset(offsetX, offsetY),
          Offset(offsetX + cubeSize, offsetY),
          paint,
        );
        canvas.drawLine(
          Offset(offsetX + cubeSize, offsetY),
          Offset(offsetX + cubeSize * 0.5, offsetY - cubeSize * 0.5),
          paint,
        );

        // Right face
        canvas.drawLine(
          Offset(offsetX + cubeSize, offsetY),
          Offset(offsetX + cubeSize, offsetY + cubeSize * 0.5),
          paint,
        );
        canvas.drawLine(
          Offset(offsetX + cubeSize, offsetY + cubeSize * 0.5),
          Offset(offsetX + cubeSize * 0.5, offsetY),
          paint,
        );

        // Left face
        canvas.drawLine(
          Offset(offsetX, offsetY + cubeSize * 0.5),
          Offset(offsetX + cubeSize * 0.5, offsetY),
          paint,
        );
        canvas.drawLine(
          Offset(offsetX, offsetY),
          Offset(offsetX, offsetY + cubeSize * 0.5),
          paint,
        );
      }
    }
  }

  void _drawWaves(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final waveHeight = spacing * 0.5;
    final waveLength = spacing * 1.5;

    for (double y = spacing; y < size.height; y += spacing) {
      final path = Path();
      for (double x = 0; x <= size.width; x += 2) {
        final dx = (x / waveLength) * 2 * 3.14159;
        final dy = sin(dx) * waveHeight;
        if (x == 0) {
          path.moveTo(x, y + dy);
        } else {
          path.lineTo(x, y + dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  void _drawTopo(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw multiple contour lines
    for (int ring = 0; ring < 5; ring++) {
      final path = Path();
      final radius = spacing * (2 + ring * 1.5);
      final centerX = size.width / 2 + cos(ring * 0.8) * spacing * 2;
      final centerY = size.height / 2 + sin(ring * 1.2) * spacing * 2;

      for (int i = 0; i <= 100; i++) {
        final angle = i * 2 * 3.14159 / 100;
        final r = radius + sin(angle * 3 + ring) * spacing * 0.5;
        final x = centerX + r * cos(angle);
        final y = centerY + r * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  void _drawPlus(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final plusSize = spacing * 0.3;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawLine(
          Offset(x - plusSize, y),
          Offset(x + plusSize, y),
          paint,
        );
        canvas.drawLine(
          Offset(x, y - plusSize),
          Offset(x, y + plusSize),
          paint,
        );
      }
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Non-symmetric patterns
  // ─────────────────────────────────────────────────────────────

  /// Randomly scattered dots of varying sizes — no grid, no symmetry.
  void _drawScatteredDots(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()..style = PaintingStyle.fill;

    final count = (size.width * size.height) / (spacing * spacing) * 2;
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = 0.8 + rand.nextDouble() * 2.5;
      paint.color = color.withValues(
        alpha: color.a * (0.4 + rand.nextDouble() * 0.6),
      );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  /// Random crosses at varied angles and sizes.
  void _drawRandomCrosses(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final count = (size.width * size.height) / (spacing * spacing * 1.5);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final arm = spacing * (0.15 + rand.nextDouble() * 0.35);
      final angle = rand.nextDouble() * pi;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawLine(Offset(-arm, 0), Offset(arm, 0), paint);
      canvas.drawLine(Offset(0, -arm), Offset(0, arm), paint);
      canvas.restore();
    }
  }

  /// Organic flow-field strokes that follow a pseudo-noise direction.
  /// AppBar-optimized flow field.
  /// - Low alpha, thin strokes, short segments.
  /// - Density fades near the bottom so the title stays readable.
  /// - Directional bias avoids pure vertical/horizontal (which fights text).
  void _drawFlowField(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final step = spacing * 0.6;

    // Top 60% of the AppBar gets full density, bottom 40% fades out
    // so the title sits on a cleaner area.
    final fadeStart = size.height * 0.55;

    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        // Skip a soft band around the vertical center where title sits
        // (helps with centerTitle: true). Remove if left-aligned only.
        final cx = size.width / 2;
        final cy = size.height * 0.6;
        final distFromTitle = sqrt(pow(x - cx, 2) + pow((y - cy) * 1.6, 2));
        final titleClear = (distFromTitle / (size.height * 0.9)).clamp(
          0.0,
          1.0,
        );

        // Base density
        final densityFalloff = y > fadeStart
            ? 1.0 - ((y - fadeStart) / (size.height - fadeStart)) * 0.7
            : 1.0;

        final localAlpha =
            color.a * 0.35 * densityFalloff * (0.35 + titleClear * 0.65);

        if (localAlpha <= 0.02) continue;

        // Pseudo-noise direction, biased away from vertical (±45° cone)
        final noise = sin(x * 0.012) + cos(y * 0.017) + sin((x + y) * 0.007);
        final angle = noise * pi * 0.55 + pi * 0.15;

        final len = spacing * (0.35 + rand.nextDouble() * 0.45);
        final dx = cos(angle) * len;
        final dy = sin(angle) * len;

        final paint = Paint()
          ..color = color.withValues(alpha: localAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);
      }
    }
  }

  /// Overlapping translucent bubbles clustered in random spots.
  void _drawBubbleCluster(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final count = (size.width * size.height) / (spacing * spacing * 2);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = spacing * (0.3 + rand.nextDouble() * 1.2);
      paint.color = color.withValues(
        alpha: color.a * (0.3 + rand.nextDouble() * 0.7),
      );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  /// Circuit-board style paths: right-angled traces with nodes.
  void _drawCircuitBoard(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final nodePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final traceCount = (size.width * size.height) / (spacing * spacing * 3);
    for (int i = 0; i < traceCount; i++) {
      final path = Path();
      double x = (rand.nextDouble() * size.width / spacing).round() * spacing;
      double y = (rand.nextDouble() * size.height / spacing).round() * spacing;
      path.moveTo(x, y);

      final segments = 2 + rand.nextInt(4);
      for (int s = 0; s < segments; s++) {
        final horizontal = rand.nextBool();
        final length = spacing * (1 + rand.nextInt(3));
        if (horizontal) {
          x += rand.nextBool() ? length : -length;
        } else {
          y += rand.nextBool() ? length : -length;
        }
        path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
      canvas.drawCircle(path.getBounds().topLeft, 2.5, nodePaint);
      canvas.drawCircle(path.getBounds().bottomRight, 2.5, nodePaint);
    }
  }

  /// Soft bokeh circles with a glow-ish look, layered non-symmetrically.
  void _drawBokeh(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()..style = PaintingStyle.fill;

    final count = (size.width * size.height) / (spacing * spacing * 2);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = spacing * (0.4 + rand.nextDouble() * 1.6);
      paint.color = color.withValues(
        alpha: color.a * (0.15 + rand.nextDouble() * 0.5),
      );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  /// Short dash strokes with random lengths and directions.
  void _drawDashStrokes(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final count = (size.width * size.height) / (spacing * spacing);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final angle = rand.nextDouble() * pi;
      final len = spacing * (0.3 + rand.nextDouble() * 0.7);
      final dx = cos(angle) * len;
      final dy = sin(angle) * len;
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);
    }
  }

  /// Confetti-like short lines in many directions.
  void _drawConfettiLines(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final count = (size.width * size.height) / (spacing * spacing * 0.8);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final angle = rand.nextDouble() * 2 * pi;
      final len = spacing * (0.2 + rand.nextDouble() * 0.5);
      paint.color = color.withValues(
        alpha: color.a * (0.4 + rand.nextDouble() * 0.6),
      );
      canvas.drawLine(
        Offset(x, y),
        Offset(x + cos(angle) * len, y + sin(angle) * len),
        paint,
      );
    }
  }

  /// Concentric wobbly rings that look like a fingerprint.
  void _drawFingerprint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final ringCount = (min(size.width, size.height) / (spacing * 0.4)).floor();

    for (int ring = 1; ring <= ringCount; ring++) {
      final path = Path();
      final baseR = ring * spacing * 0.4;
      final segments = 100;
      for (int i = 0; i <= segments; i++) {
        final angle = i * 2 * pi / segments;
        // Non-symmetric wobble
        final wobble =
            sin(angle * 5 + ring * 0.7) * spacing * 0.15 +
            cos(angle * 3 - ring * 0.4) * spacing * 0.1;
        final r = baseR + wobble;
        final x = centerX + r * cos(angle);
        final y = centerY + r * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  /// Cracked glass: jagged radiating lines from a few seed points.
  void _drawCrackedGlass(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final seedCount = 2 + rand.nextInt(3);
    for (int s = 0; s < seedCount; s++) {
      final cx = rand.nextDouble() * size.width;
      final cy = rand.nextDouble() * size.height;
      final spokes = 5 + rand.nextInt(6);

      for (int i = 0; i < spokes; i++) {
        final baseAngle = (i / spokes) * 2 * pi + rand.nextDouble() * 0.3;
        final path = Path()..moveTo(cx, cy);
        double x = cx;
        double y = cy;
        final segments = 3 + rand.nextInt(4);
        double angle = baseAngle;

        for (int j = 0; j < segments; j++) {
          final len = spacing * (0.4 + rand.nextDouble() * 0.8);
          angle += (rand.nextDouble() - 0.5) * 0.8;
          x += cos(angle) * len;
          y += sin(angle) * len;
          path.lineTo(x, y);

          // Occasional branch
          if (rand.nextBool() && j < segments - 1) {
            final branchAngle = angle + (rand.nextBool() ? 1 : -1) * 0.7;
            final bLen = spacing * (0.3 + rand.nextDouble() * 0.5);
            path.moveTo(x, y);
            path.lineTo(
              x + cos(branchAngle) * bLen,
              y + sin(branchAngle) * bLen,
            );
            path.moveTo(x, y);
          }
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  /// Constellation: scattered dots connected by thin lines to nearby dots.
  void _drawConstellation(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final count = (size.width * size.height) / (spacing * spacing * 2);
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      points.add(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
      );
    }

    // Connect close points
    for (int i = 0; i < points.length; i++) {
      for (int j = i + 1; j < points.length; j++) {
        if ((points[i] - points[j]).distance < spacing * 1.8) {
          canvas.drawLine(points[i], points[j], linePaint);
        }
      }
    }

    for (final p in points) {
      canvas.drawCircle(p, 1.6 + rand.nextDouble() * 1.4, dotPaint);
    }
  }

  /// Rain: slanted streaks with varied lengths and opacities.
  void _drawRainStreaks(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final count = (size.width * size.height) / (spacing * spacing * 0.6);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final len = spacing * (0.6 + rand.nextDouble() * 1.8);
      final angle =
          pi * 0.75 + (rand.nextDouble() - 0.5) * 0.2; // mostly downward-left
      final dx = cos(angle) * len;
      final dy = sin(angle) * len;

      paint
        ..color = color.withValues(
          alpha: color.a * (0.2 + rand.nextDouble() * 0.6),
        )
        ..strokeWidth = 0.8 + rand.nextDouble() * 1.2;
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);
    }
  }

  /// Moss / organic blobs: soft irregular filled shapes.
  void _drawMossSpots(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()..style = PaintingStyle.fill;

    final count = (size.width * size.height) / (spacing * spacing * 2);
    for (int i = 0; i < count; i++) {
      final cx = rand.nextDouble() * size.width;
      final cy = rand.nextDouble() * size.height;
      final baseR = spacing * (0.4 + rand.nextDouble() * 1.0);
      final lobes = 5 + rand.nextInt(5);

      final path = Path();
      for (int j = 0; j <= 40; j++) {
        final angle = j * 2 * pi / 40;
        final wobble = sin(angle * lobes + rand.nextDouble()) * baseR * 0.35;
        final r = baseR + wobble;
        final x = cx + r * cos(angle);
        final y = cy + r * sin(angle);
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      paint.color = color.withValues(
        alpha: color.a * (0.2 + rand.nextDouble() * 0.5),
      );
      canvas.drawPath(path, paint);
    }
  }

  /// Woven fiber texture: criss-crossing curved strands.
  void _drawWovenFibers(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    // Horizontal-ish strands
    for (double y = 0; y < size.height + spacing; y += spacing * 0.9) {
      final path = Path();
      for (double x = 0; x <= size.width; x += 4) {
        final wobble = sin(x * 0.05 + y * 0.1) * spacing * 0.25;
        if (x == 0) {
          path.moveTo(x, y + wobble);
        } else {
          path.lineTo(x, y + wobble);
        }
      }
      paint.color = color.withValues(
        alpha: color.a * (0.4 + rand.nextDouble() * 0.4),
      );
      canvas.drawPath(path, paint);
    }

    // Vertical-ish strands
    for (double x = 0; x < size.width + spacing; x += spacing * 0.9) {
      final path = Path();
      for (double y = 0; y <= size.height; y += 4) {
        final wobble = cos(y * 0.05 + x * 0.1) * spacing * 0.25;
        if (y == 0) {
          path.moveTo(x + wobble, y);
        } else {
          path.lineTo(x + wobble, y);
        }
      }
      paint.color = color.withValues(
        alpha: color.a * (0.3 + rand.nextDouble() * 0.4),
      );
      canvas.drawPath(path, paint);
    }
  }

  void _drawHeaderStrokes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (double x = -size.height; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // AppBar-safe patterns (v2)
  // All: low alpha, no focal center, no vertical/horizontal bias
  // ─────────────────────────────────────────────────────────────

  /// Soft flowing gradient-like bands. No hard edges — reads as ambient
  /// tint, never competes with title.
  void _drawAuroraVeil(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final bandCount = (size.height / spacing).ceil() + 2;

    for (int i = 0; i < bandCount; i++) {
      final yBase = i * spacing;
      final path = Path()..moveTo(0, yBase);

      // Wavy top edge
      for (double x = 0; x <= size.width; x += 6) {
        final wobble =
            sin(x * 0.012 + i * 1.3) * spacing * 0.35 +
            cos(x * 0.007 - i * 0.8) * spacing * 0.2;
        path.lineTo(x, yBase + wobble);
      }
      // Wavy bottom edge (reverse)
      for (double x = size.width; x >= 0; x -= 6) {
        final wobble =
            sin(x * 0.012 + i * 1.3 + 0.6) * spacing * 0.35 +
            cos(x * 0.007 - i * 0.8 + 0.4) * spacing * 0.2;
        path.lineTo(x, yBase + spacing * 0.9 + wobble);
      }
      path.close();

      paint.color = color.withValues(alpha: color.a * (0.10 + (i % 3) * 0.04));
      canvas.drawPath(path, paint);
    }
  }

  /// Parallel diagonal strokes with subtle spacing jitter. Clean, premium.
  void _drawDiagonalMesh(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    final total = size.width + size.height;
    for (double i = -size.height; i < total; i += spacing * 1.2) {
      final jitter = (rand.nextDouble() - 0.5) * spacing * 0.4;
      final alpha = color.a * (0.25 + rand.nextDouble() * 0.35);
      paint.color = color.withValues(alpha: alpha);

      // 60° angle — reads as light diagonal, not aggressive
      final dx = cos(pi / 3);
      final dy = sin(pi / 3);
      final start = Offset(i + jitter, 0);
      final end = Offset(
        i + jitter + dx * size.height * 1.8,
        dy * size.height * 1.8,
      );
      canvas.drawLine(start, end, paint);
    }
  }

  /// Small drifting particles with directional tails — reads as gentle wind.
  void _drawParticleDrift(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final count = (size.width * size.height) / (spacing * spacing * 1.6);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final len = spacing * (0.4 + rand.nextDouble() * 0.9);
      final angle = pi * 0.1 + (rand.nextDouble() - 0.5) * 0.35; // gentle tilt
      final dx = cos(angle) * len;
      final dy = sin(angle) * len;

      paint
        ..color = color.withValues(
          alpha: color.a * (0.2 + rand.nextDouble() * 0.5),
        )
        ..strokeWidth = 0.7 + rand.nextDouble() * 0.6;
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);

      // Tiny dot at head
      canvas.drawCircle(
        Offset(x + dx, y + dy),
        0.9,
        Paint()..color = paint.color,
      );
    }
  }

  /// A few long diagonal streaks with fading tails, like shooting stars.
  void _drawCometTrails(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final count = 6 + rand.nextInt(6);

    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final len = spacing * (2.5 + rand.nextDouble() * 2.5);
      final angle = pi * 0.15 + (rand.nextDouble() - 0.5) * 0.5;
      final dx = cos(angle) * len;
      final dy = sin(angle) * len;

      final gradientPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: color.a * 0.6),
          ],
        ).createShader(Rect.fromPoints(Offset(x, y), Offset(x + dx, y + dy)))
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), gradientPaint);
      canvas.drawCircle(
        Offset(x + dx, y + dy),
        1.4,
        Paint()..color = color.withValues(alpha: color.a * 0.7),
      );
    }
  }

  /// Flowing horizontal-ish silk lines with varying amplitudes.
  void _drawSilkFolds(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    final lines = (size.height / (spacing * 0.7)).ceil() + 2;
    for (int i = 0; i < lines; i++) {
      final yBase = i * spacing * 0.7;
      final amp = spacing * (0.25 + (i % 3) * 0.15);
      final freq = 0.012 + (i % 4) * 0.003;
      final phase = i * 0.9;

      final path = Path();
      for (double x = 0; x <= size.width; x += 4) {
        final y =
            yBase +
            sin(x * freq + phase) * amp +
            cos(x * freq * 0.6 + phase * 1.3) * amp * 0.4;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      paint.color = color.withValues(alpha: color.a * (0.25 + (i % 3) * 0.1));
      canvas.drawPath(path, paint);
    }
  }

  /// Thin branching lightning-like veins — subtle electrical energy.
  void _drawLightningVeins(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: color.a * 0.5);

    final bolts = 3 + rand.nextInt(4);
    for (int b = 0; b < bolts; b++) {
      double x = rand.nextDouble() * size.width * 0.3;
      double y = rand.nextDouble() * size.height;
      final path = Path()..moveTo(x, y);

      final segments = 8 + rand.nextInt(6);
      final baseAngle = (rand.nextDouble() - 0.5) * 0.4; // mostly horizontal
      for (int s = 0; s < segments; s++) {
        final step = spacing * (0.5 + rand.nextDouble() * 0.6);
        final angle = baseAngle + (rand.nextDouble() - 0.5) * 0.8;
        x += cos(angle) * step;
        y += sin(angle) * step;
        path.lineTo(x, y);

        // Occasional small branch
        if (rand.nextDouble() < 0.25) {
          final bAngle = angle + (rand.nextBool() ? 0.9 : -0.9);
          final bLen = step * 0.6;
          canvas.drawLine(
            Offset(x, y),
            Offset(x + cos(bAngle) * bLen, y + sin(bAngle) * bLen),
            paint,
          );
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  /// Soft horizontal dune ridges — layered waves reading as landscape.
  void _drawDuneRidges(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    final ridges = 4 + (size.height / spacing).floor();
    for (int i = 0; i < ridges; i++) {
      final yBase = i * spacing * 0.85;
      final amp = spacing * (0.4 + (i % 2) * 0.25);
      final freq = 0.008 + (i % 3) * 0.002;
      final phase = i * 1.4;

      final path = Path();
      for (double x = 0; x <= size.width; x += 5) {
        final y = yBase + sin(x * freq + phase) * amp;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      paint.color = color.withValues(alpha: color.a * (0.2 + (i % 4) * 0.08));
      canvas.drawPath(path, paint);
    }
  }

  /// Horizontal waveform bars of varying height — reads as ambient audio.
  void _drawSoundWave(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final barWidth = spacing * 0.35;
    final gap = spacing * 0.25;
    final centerY = size.height * 0.5;

    final paint = Paint()..style = PaintingStyle.fill;
    for (double x = 0; x < size.width; x += barWidth + gap) {
      final amp = 0.15 + rand.nextDouble() * 0.35;
      final h = size.height * amp;
      paint.color = color.withValues(
        alpha: color.a * (0.2 + rand.nextDouble() * 0.35),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, centerY - h / 2, barWidth, h),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  /// Scattered rotated triangular shards — subtle broken-glass mosaic,
  /// but too small to create a focal point.
  void _drawMosaicShards(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = color.withValues(alpha: color.a * 0.4);

    final count = (size.width * size.height) / (spacing * spacing * 1.2);
    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = spacing * (0.25 + rand.nextDouble() * 0.5);
      final angle = rand.nextDouble() * pi;

      final path = Path();
      for (int v = 0; v < 3; v++) {
        final a = angle + v * 2 * pi / 3 + (rand.nextDouble() - 0.5) * 0.4;
        final px = x + cos(a) * r;
        final py = y + sin(a) * r;
        if (v == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  /// Long, sweeping ribbon curves — like aurora borealis but line-based.
  void _drawAuroraRibbons(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final ribbons = 3 + rand.nextInt(3);
    for (int r = 0; r < ribbons; r++) {
      final yBase = size.height * (0.2 + rand.nextDouble() * 0.6);
      final amp = spacing * (0.5 + rand.nextDouble() * 0.9);
      final freq = 0.006 + rand.nextDouble() * 0.008;
      final phase = rand.nextDouble() * pi * 2;

      final path = Path();
      for (double x = 0; x <= size.width; x += 4) {
        final y = yBase + sin(x * freq + phase) * amp;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      paint
        ..color = color.withValues(
          alpha: color.a * (0.25 + rand.nextDouble() * 0.3),
        )
        ..strokeWidth = 0.8 + rand.nextDouble() * 1.0;
      canvas.drawPath(path, paint);
    }
  }

  /// Fine, angled barb strokes emanating from invisible curved spines —
  /// reads as feather texture, very light and elegant.
  void _drawFeatherBarbs(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;

    // A few curved "spines" spread across the bar
    final spines = 2 + rand.nextInt(2);
    for (int s = 0; s < spines; s++) {
      final yBase = size.height * (0.3 + rand.nextDouble() * 0.4);
      final amp = spacing * (0.3 + rand.nextDouble() * 0.5);
      final freq = 0.008 + rand.nextDouble() * 0.006;
      final phase = rand.nextDouble() * pi * 2;

      for (double x = 0; x <= size.width; x += spacing * 0.35) {
        final spineY = yBase + sin(x * freq + phase) * amp;
        // tangent angle
        final tangent = cos(x * freq + phase) * amp * freq;
        final baseAngle = atan(tangent);

        // Two barbs, one up, one down
        final len = spacing * (0.35 + rand.nextDouble() * 0.35);
        for (final dir in [-1, 1]) {
          final angle = baseAngle + dir * (pi * 0.55);
          paint.color = color.withValues(
            alpha: color.a * (0.2 + rand.nextDouble() * 0.35),
          );
          canvas.drawLine(
            Offset(x, spineY),
            Offset(x + cos(angle) * len, spineY + sin(angle) * len),
            paint,
          );
        }
      }
    }
  }

  /// Sparse twinkling dots with varied brightness — like a night sky.
  /// No constellation lines (those get busy); just depth.
  /// Dense star field with subtle depth.
  /// No constellation lines — keeps the background clean.
  void _drawStarField(Canvas canvas, Size size) {
    final rand = Random(pattern.hashCode);
    final paint = Paint()..style = PaintingStyle.fill;

    // Increase density: lower divisor = more stars.
    final count = (size.width * size.height) / (spacing * spacing * 1);

    for (int i = 0; i < count; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;

      // Slightly wider size range for better depth.
      final r = 0.35 + rand.nextDouble() * 1.6;

      paint.color = color.withValues(
        alpha: color.a * (0.12 + rand.nextDouble() * 0.65),
      );

      canvas.drawCircle(Offset(x, y), r, paint);
    }

    // More bright stars.
    final brightCount = 6 + rand.nextInt(5);

    for (int i = 0; i < brightCount; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;

      // Main star.
      paint.color = color.withValues(alpha: color.a * 0.8);

      canvas.drawCircle(Offset(x, y), 1.8, paint);

      // Subtle cross glow.
      final gp = Paint()
        ..color = color.withValues(alpha: color.a * 0.28)
        ..strokeWidth = 0.6;

      canvas.drawLine(Offset(x - 5, y), Offset(x + 5, y), gp);

      canvas.drawLine(Offset(x, y - 5), Offset(x, y + 5), gp);
    }
  }

  /// Interference pattern from overlapping wave sources — subtle moiré.
  /// Guaranteed non-symmetric because sources are off-center.
  void _drawRippleInterference(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = color.withValues(alpha: color.a * 0.22);

    // Off-center wave sources
    final sources = [
      Offset(size.width * 0.15, size.height * 0.3),
      Offset(size.width * 0.85, size.height * 0.7),
      Offset(size.width * 0.5, size.height * 1.1),
    ];

    final step = spacing * 0.6;
    for (double x = 0; x <= size.width; x += step) {
      for (double y = 0; y <= size.height; y += step) {
        double sum = 0;
        for (final s in sources) {
          final d = sqrt(pow(x - s.dx, 2) + pow(y - s.dy, 2));
          sum += sin(d * 0.15);
        }
        // Draw short tick where interference is near crest
        if (sum.abs() > 1.2) {
          final len = spacing * 0.15;
          canvas.drawLine(Offset(x - len, y), Offset(x + len, y), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant PatternPainter oldDelegate) {
    return oldDelegate.pattern != pattern ||
        oldDelegate.color != color ||
        oldDelegate.spacing != spacing;
  }
}
