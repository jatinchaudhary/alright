import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/animations/spring_curves.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import 'shimmer_cta_button.dart';

/// Full-screen paywall overlay with animated blur + slide-up card.
///
/// Uses staggered animations: blur fades in first, then the card
/// slides up with an overshoot spring curve for premium feel.
class RetentionPaywall extends StatefulWidget {
  const RetentionPaywall({
    super.key,
    required this.isVisible,
    required this.onUnlock,
    this.videoTitle = '',
    this.episodeInfo = '',
  });

  final bool isVisible;
  final VoidCallback onUnlock;
  final String videoTitle;
  final String episodeInfo;

  @override
  State<RetentionPaywall> createState() => _RetentionPaywallState();
}

class _RetentionPaywallState extends State<RetentionPaywall>
    with TickerProviderStateMixin {
  late final AnimationController _blurCtrl;
  late final AnimationController _cardCtrl;
  late final Animation<double> _blur;
  late final Animation<double> _dim;
  late final Animation<Offset> _slide;

  bool _showOverlay = false;

  @override
  void initState() {
    super.initState();
    _blurCtrl = AnimationController(
      vsync: this,
      duration: AppConstants.blurFadeDuration,
    );
    _cardCtrl = AnimationController(
      vsync: this,
      duration: AppConstants.paywallSlideDuration,
    );

    _blur = Tween(begin: 0.0, end: AppConstants.maxBlurSigma).animate(
      CurvedAnimation(parent: _blurCtrl, curve: Curves.easeOut),
    );
    _dim = Tween(begin: 0.0, end: 0.45).animate(
      CurvedAnimation(parent: _blurCtrl, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardCtrl,
      curve: SpringCurves.overshoot,
    ));

    _blurCtrl.addStatusListener(_handleAnimStatus);
    _cardCtrl.addStatusListener(_handleAnimStatus);
  }

  void _handleAnimStatus(AnimationStatus _) {
    final shouldShow =
        _blurCtrl.value > 0 || _cardCtrl.value > 0 || widget.isVisible;
    if (shouldShow != _showOverlay) {
      setState(() => _showOverlay = shouldShow);
    }
  }

  @override
  void didUpdateWidget(RetentionPaywall oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible && !oldWidget.isVisible) {
      _animateIn();
    } else if (!widget.isVisible && oldWidget.isVisible) {
      _animateOut();
    }
  }

  void _animateIn() {
    setState(() => _showOverlay = true);
    _blurCtrl.forward();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _cardCtrl.forward();
    });
  }

  void _animateOut() {
    _cardCtrl.reverse();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _blurCtrl.reverse();
    });
  }

  @override
  void dispose() {
    _blurCtrl.removeStatusListener(_handleAnimStatus);
    _cardCtrl.removeStatusListener(_handleAnimStatus);
    _blurCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showOverlay) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: Listenable.merge([_blurCtrl, _cardCtrl]),
      builder: (context, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Blur + dim backdrop
            if (_blur.value > 0.01)
              BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: _blur.value,
                  sigmaY: _blur.value,
                ),
                child: Container(
                  color: Colors.black.withValues(alpha: _dim.value),
                ),
              ),
            // Card
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: _slide,
                child: _PaywallCard(
                  videoTitle: widget.videoTitle,
                  episodeInfo: widget.episodeInfo,
                  onUnlock: widget.onUnlock,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PaywallCard extends StatelessWidget {
  const _PaywallCard({
    required this.videoTitle,
    required this.episodeInfo,
    required this.onUnlock,
  });

  final String videoTitle;
  final String episodeInfo;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 48),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1C1C1E), Color(0xFF121214)],
        ),
        border: Border.all(color: Colors.white10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 40,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lock icon
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE50914).withValues(alpha: 0.2),
                  const Color(0xFFE50914).withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.lock_rounded,
              color: Color(0xFFE50914),
              size: 24,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.episodeLocked,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            videoTitle.isNotEmpty
                ? AppStrings.continueWatching(videoTitle)
                : AppStrings.watchFullEpisode,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 24),
          ShimmerCTAButton(
            label: AppStrings.unlockEpisode,
            onPressed: onUnlock,
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.tryFree,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
