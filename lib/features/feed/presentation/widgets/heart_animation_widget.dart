import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_constants.dart';

/// A single animated heart that plays a Lottie animation then removes itself.
class HeartAnimationWidget extends StatefulWidget {
  const HeartAnimationWidget({
    super.key,
    required this.position,
    required this.onComplete,
  });

  final Offset position;
  final VoidCallback onComplete;

  @override
  State<HeartAnimationWidget> createState() => _HeartAnimationWidgetState();
}

class _HeartAnimationWidgetState extends State<HeartAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.heartDuration,
    );
    _controller.forward().then((_) {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = AppConstants.heartSize;
    return Positioned(
      left: widget.position.dx - size / 2,
      top: widget.position.dy - size / 2,
      child: IgnorePointer(
        child: SizedBox(
          width: size,
          height: size,
          child: Lottie.asset(
            AppAssets.doubleTapAnimation,
            controller: _controller,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
