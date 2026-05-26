import 'package:equatable/equatable.dart';
import '../../data/models/video_item.dart';

enum FeedStatus { initial, loading, loaded, error }

class FeedState extends Equatable {
  const FeedState({
    this.status = FeedStatus.initial,
    this.videos = const [],
    this.currentIndex = 0,
    this.likedVideos = const {},
    this.unlockedVideos = const {},
    this.activePaywallIndex,
  });

  final FeedStatus status;
  final List<VideoItem> videos;
  final int currentIndex;
  final Set<int> likedVideos;
  final Set<int> unlockedVideos;
  final int? activePaywallIndex;

  bool get isPaywallVisible => activePaywallIndex != null;
  bool isVideoUnlocked(int index) => unlockedVideos.contains(index);

  FeedState copyWith({
    FeedStatus? status,
    List<VideoItem>? videos,
    int? currentIndex,
    Set<int>? likedVideos,
    Set<int>? unlockedVideos,
    int? Function()? activePaywallIndex,
  }) {
    return FeedState(
      status: status ?? this.status,
      videos: videos ?? this.videos,
      currentIndex: currentIndex ?? this.currentIndex,
      likedVideos: likedVideos ?? this.likedVideos,
      unlockedVideos: unlockedVideos ?? this.unlockedVideos,
      activePaywallIndex: activePaywallIndex != null
          ? activePaywallIndex()
          : this.activePaywallIndex,
    );
  }

  @override
  List<Object?> get props => [
        status,
        videos,
        currentIndex,
        likedVideos,
        unlockedVideos,
        activePaywallIndex,
      ];
}
