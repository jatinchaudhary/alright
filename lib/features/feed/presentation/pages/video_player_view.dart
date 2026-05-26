import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/video_item.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/double_tap_like_overlay.dart';
import '../widgets/retention_paywall.dart';
import '../widgets/video_loading_placeholder.dart';
import '../widgets/video_progress_scrubber.dart';

/// A single page in the vertical feed.
///
/// Owns its [VideoPlayerController] lifecycle, monitors position for
/// the 10-second paywall trigger, and coordinates play/pause via BLoC.
class VideoPlayerView extends StatefulWidget {
  const VideoPlayerView({
    super.key,
    required this.index,
    required this.video,
  });

  final int index;
  final VideoItem video;

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView>
    with AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _paywallTriggered = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    final ctrl = VideoPlayerController.asset(widget.video.assetPath);
    _controller = ctrl;
    try {
      await ctrl.initialize();
      ctrl.setLooping(true);
      ctrl.addListener(_positionListener);
      if (!mounted) {
        ctrl.dispose();
        return;
      }
      // Dummy delay on 3rd video to showcase skeleton loading
      if (widget.index == 2) {
        await Future.delayed(const Duration(seconds: 2));
        if (!mounted) return;
      }
      setState(() => _initialized = true);
      // Auto-play if this is the current page
      final bloc = context.read<FeedBloc>();
      if (bloc.state.currentIndex == widget.index &&
          !bloc.state.isPaywallVisible) {
        ctrl.play();
      }
    } catch (_) {
      // Controller init failed — placeholder stays visible
    }
  }

  void _positionListener() {
    if (!mounted || _paywallTriggered) return;
    final ctrl = _controller;
    if (ctrl == null) return;

    final pos = ctrl.value.position;
    final bloc = context.read<FeedBloc>();

    if (pos >= AppConstants.paywallTrigger &&
        !bloc.state.isVideoUnlocked(widget.index)) {
      _paywallTriggered = true;
      ctrl.pause();
      bloc.add(FeedPaywallTriggered(widget.index));
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_positionListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required for AutomaticKeepAliveClientMixin

    return BlocListener<FeedBloc, FeedState>(
      listenWhen: (prev, curr) =>
          prev.currentIndex != curr.currentIndex ||
          prev.activePaywallIndex != curr.activePaywallIndex,
      listener: (context, state) {
        final ctrl = _controller;
        if (ctrl == null || !_initialized) return;

        final isCurrentPage = state.currentIndex == widget.index;
        final isPaywalled = state.activePaywallIndex == widget.index;

        if (isCurrentPage && !isPaywalled) {
          ctrl.play();
          // Reset paywall trigger if returning to an un-unlocked video
          if (!state.isVideoUnlocked(widget.index) && _paywallTriggered) {
            ctrl.seekTo(Duration.zero);
            _paywallTriggered = false;
          }
        } else {
          ctrl.pause();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ---- Video / Placeholder ----
          RepaintBoundary(
            child: _initialized && _controller != null
                ? _FullScreenVideo(controller: _controller!)
                : const VideoLoadingPlaceholder(),
          ),

          // ---- Gradient vignette for text readability ----
          if (_initialized) const _GradientVignette(),

          // ---- Double-tap like overlay ----
          if (_initialized)
            DoubleTapLikeOverlay(
              onDoubleTap: () => context
                  .read<FeedBloc>()
                  .add(FeedVideoLiked(widget.index)),
              child: const SizedBox.expand(),
            ),

          // ---- Video info ----
          if (_initialized)
            Positioned(
              left: 16,
              right: 80,
              bottom: 52,
              child: _VideoInfo(video: widget.video),
            ),

          // ---- Progress scrubber ----
          if (_initialized && _controller != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressScrubber(controller: _controller!),
            ),

          // ---- Paywall ----
          BlocSelector<FeedBloc, FeedState, bool>(
            selector: (state) => state.activePaywallIndex == widget.index,
            builder: (context, showPaywall) => RetentionPaywall(
              isVisible: showPaywall,
              videoTitle: widget.video.title,
              episodeInfo: widget.video.episodeInfo,
              onUnlock: () => context
                  .read<FeedBloc>()
                  .add(FeedPaywallDismissed(widget.index)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fills the screen with the video, center-cropped.
class _FullScreenVideo extends StatelessWidget {
  const _FullScreenVideo({required this.controller});
  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}

/// Subtle top + bottom gradients so overlaid text is always readable.
class _GradientVignette extends StatelessWidget {
  const _GradientVignette();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          Container(
            height: 120,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
          ),
          const Spacer(),
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoInfo extends StatelessWidget {
  const _VideoInfo({required this.video});
  final VideoItem video;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          video.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          video.episodeInfo,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
