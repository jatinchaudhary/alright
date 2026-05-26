import 'package:flutter/material.dart';

class ProgressBarPainter extends CustomPainter {
  ProgressBarPainter({
    required this.progress,
    required this.buffered,
    required this.barHeight,
    this.progressColor = const Color(0xFFE50914),
    this.bufferedColor = const Color(0x44FFFFFF),
    this.backgroundColor = const Color(0x22FFFFFF),
  });

  final double progress;
  final double buffered;
  final double barHeight;
  final Color progressColor;
  final Color bufferedColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final radius = Radius.circular(barHeight / 2);
    final y = size.height - barHeight;

    // Background track
    paint.color = backgroundColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, y, size.width, barHeight),
        radius,
      ),
      paint,
    );

    // Buffered range
    final bufferedWidth = (size.width * buffered.clamp(0.0, 1.0));
    if (bufferedWidth > 0) {
      paint.color = bufferedColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y, bufferedWidth, barHeight),
          radius,
        ),
        paint,
      );
    }

    // Progress
    final progressWidth = (size.width * progress.clamp(0.0, 1.0));
    if (progressWidth > 0) {
      paint.color = progressColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y, progressWidth, barHeight),
          radius,
        ),
        paint,
      );
    }

    // Thumb dot — only when bar is expanded (dragging)
    if (barHeight > 4.0) {
      final thumbRadius = barHeight * 1.2;
      paint.color = Colors.white;
      canvas.drawCircle(
        Offset(progressWidth.clamp(thumbRadius, size.width - thumbRadius),
            y + barHeight / 2),
        thumbRadius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ProgressBarPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      buffered != oldDelegate.buffered ||
      barHeight != oldDelegate.barHeight;
}
