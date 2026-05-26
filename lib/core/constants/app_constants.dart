abstract final class AppConstants {
  // Video feed
  static const int videoCount = 4;

  // Paywall
  static const Duration paywallTrigger = Duration(seconds: 10);
  static const double maxBlurSigma = 20.0;

  // Animations
  static const Duration heartDuration = Duration(milliseconds: 800);
  static const Duration paywallSlideDuration = Duration(milliseconds: 600);
  static const Duration blurFadeDuration = Duration(milliseconds: 400);
  static const Duration shimmerSweepCycle = Duration(seconds: 3);
  static const Duration scrubberExpandDuration = Duration(milliseconds: 200);

  // Sizes
  static const double heartSize = 180.0;
  static const double progressBarHeight = 3.0;
  static const double progressBarExpandedHeight = 6.0;
  static const double scrubberHitAreaHeight = 44.0;
  static const double tooltipBottomOffset = 28.0;
}
