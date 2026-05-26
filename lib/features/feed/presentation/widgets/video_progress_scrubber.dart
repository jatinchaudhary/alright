import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/duration_extensions.dart';
import '../painters/progress_bar_painter.dart';

/// Custom-painted progress scrubber that expands on drag and shows
/// a time-preview tooltip following the finger.
class VideoProgressScrubber extends StatefulWidget {
  const VideoProgressScrubber({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  State<VideoProgressScrubber> createState() => _VideoProgressScrubberState();
}

class _VideoProgressScrubberState extends State<VideoProgressScrubber>
    with SingleTickerProviderStateMixin {
  bool _isDragging = false;
  double _dragProgress = 0.0;

  late final AnimationController _expandCtrl;
  late final Animation<double> _barHeight;

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController(
      vsync: this,
      duration: AppConstants.scrubberExpandDuration,
    );
    _barHeight = Tween<double>(
      begin: AppConstants.progressBarHeight,
      end: AppConstants.progressBarExpandedHeight,
    ).animate(CurvedAnimation(parent: _expandCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    super.dispose();
  }

  double _progressFromValue(VideoPlayerValue v) {
    if (v.duration.inMilliseconds <= 0) return 0.0;
    return v.position.inMilliseconds / v.duration.inMilliseconds;
  }

  double _bufferedFromValue(VideoPlayerValue v) {
    if (v.buffered.isEmpty || v.duration.inMilliseconds <= 0) return 0.0;
    return v.buffered.last.end.inMilliseconds / v.duration.inMilliseconds;
  }

  void _onDragStart(DragStartDetails details) {
    _isDragging = true;
    _updateDragProgress(details.localPosition.dx);
    _expandCtrl.forward();
    HapticFeedback.lightImpact();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _updateDragProgress(details.localPosition.dx);
  }

  void _onDragEnd(DragEndDetails _) {
    final duration = widget.controller.value.duration;
    widget.controller.seekTo(duration * _dragProgress);
    _isDragging = false;
    _expandCtrl.reverse();
  }

  void _updateDragProgress(double localX) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    setState(() {
      _dragProgress = (localX / box.size.width).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppConstants.scrubberHitAreaHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: ValueListenableBuilder<VideoPlayerValue>(
          valueListenable: widget.controller,
          builder: (context, value, _) {
            final progress =
                _isDragging ? _dragProgress : _progressFromValue(value);
            final buffered = _bufferedFromValue(value);

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                // Time tooltip
                if (_isDragging)
                  _TimeTooltip(
                    progress: _dragProgress,
                    duration: value.duration,
                    parentWidth: MediaQuery.sizeOf(context).width,
                  ),
                // Painted bar
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedBuilder(
                    animation: _barHeight,
                    builder: (context, _) => RepaintBoundary(
                      child: CustomPaint(
                        size: Size(double.infinity, _barHeight.value + 8),
                        painter: ProgressBarPainter(
                          progress: progress,
                          buffered: buffered,
                          barHeight: _barHeight.value,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TimeTooltip extends StatelessWidget {
  const _TimeTooltip({
    required this.progress,
    required this.duration,
    required this.parentWidth,
  });

  final double progress;
  final Duration duration;
  final double parentWidth;

  @override
  Widget build(BuildContext context) {
    final current = duration * progress;
    const tooltipWidth = 90.0;
    final left =
        (progress * parentWidth - tooltipWidth / 2).clamp(4.0, parentWidth - tooltipWidth - 4);

    return Positioned(
      left: left,
      bottom: AppConstants.tooltipBottomOffset,
      child: Container(
        width: tooltipWidth,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(
          '${current.mmss} / ${duration.mmss}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
