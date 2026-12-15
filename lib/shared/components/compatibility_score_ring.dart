import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/astromett_colors.dart';

/// Custom-painted compatibility indicator supporting Light and Dark tokens.
class CompatibilityScoreRing extends StatelessWidget {
  const CompatibilityScoreRing({
    super.key,
    required this.score,
    this.size = 56,
    this.subtitle,
    this.scoreLabel,
    this.strokeWidth,
  });

  final int score;
  final double size;
  final String? subtitle;
  final String? scoreLabel;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.astroColors;
    final trackColor = context.isDarkMode
        ? c.brandPrimary.withValues(alpha: 0.18)
        : const Color(0xFFEEE8FA);
    final effectiveStroke = strokeWidth ?? (size >= 100 ? 6.5 : 4.5);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: score < 0 ? 0.0 : (score.clamp(0, 100)) / 100,
          trackColor: trackColor,
          startColor: c.brandPrimary,
          endColor: c.brandSecondary,
          strokeWidth: effectiveStroke,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                scoreLabel ?? (score < 0 ? '--%' : '$score%'),
                style: AppTypography.mono(
                  c,
                  fontSize: size * 0.24,
                  fontWeight: FontWeight.w600,
                  color: score < 0 ? c.textMuted : c.brandPrimary,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: size * 0.13, color: c.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth - 2) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = startColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
