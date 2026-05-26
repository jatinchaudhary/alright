import 'dart:math';
import 'package:flutter/material.dart';

/// Branded ghost placeholder with shimmer effect.
/// Replaces CircularProgressIndicator with premium skeleton UI.
class VideoLoadingPlaceholder extends StatefulWidget {
  const VideoLoadingPlaceholder({super.key});

  @override
  State<VideoLoadingPlaceholder> createState() =>
      _VideoLoadingPlaceholderState();
}

class _VideoLoadingPlaceholderState extends State<VideoLoadingPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pulse = (sin(_controller.value * 2 * pi) + 1) / 2;
        return Container(
          color: const Color(0xFF0A0A0A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Breathing circle animation
              Center(
                child: Transform.scale(
                  scale: 0.8 + 0.4 * pulse,
                  child: Opacity(
                    opacity: 0.15 + 0.35 * pulse,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Shimmer skeleton lines at bottom
              Positioned(
                left: 20,
                right: 80,
                bottom: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerLine(
                        width: 180, animValue: _controller.value),
                    const SizedBox(height: 10),
                    _ShimmerLine(
                        width: 120, animValue: _controller.value),
                  ],
                ),
              ),
              // Progress bar skeleton at very bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _ShimmerLine(
                  width: double.infinity,
                  height: 3,
                  animValue: _controller.value,
                  borderRadius: 0,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({
    required this.width,
    required this.animValue,
    this.height = 12,
    this.borderRadius = 6,
  });

  final double width;
  final double animValue;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment(-1.0 + 2.0 * animValue, 0),
          end: Alignment(2.0 * animValue, 0),
          colors: const [
            Color(0xFF1C1C1E),
            Color(0xFF2C2C2E),
            Color(0xFF1C1C1E),
          ],
        ),
      ),
    );
  }
}
