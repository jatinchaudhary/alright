import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/video_repository.dart';
import 'feed_event.dart';
import 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc({required VideoRepository repository})
      : _repository = repository,
        super(const FeedState()) {
    on<FeedStarted>(_onStarted);
    on<FeedPageChanged>(_onPageChanged);
    on<FeedVideoLiked>(_onVideoLiked);
    on<FeedPaywallTriggered>(_onPaywallTriggered);
    on<FeedPaywallDismissed>(_onPaywallDismissed);
  }

  final VideoRepository _repository;

  void _onStarted(FeedStarted event, Emitter<FeedState> emit) {
    emit(state.copyWith(status: FeedStatus.loading));
    final videos = _repository.getVideos();
    emit(state.copyWith(status: FeedStatus.loaded, videos: videos));
  }

  void _onPageChanged(FeedPageChanged event, Emitter<FeedState> emit) {
    emit(state.copyWith(
      currentIndex: event.index,
      activePaywallIndex: () => null,
    ));
  }

  void _onVideoLiked(FeedVideoLiked event, Emitter<FeedState> emit) {
    final liked = Set<int>.from(state.likedVideos)..add(event.index);
    emit(state.copyWith(likedVideos: liked));
  }

  void _onPaywallTriggered(
    FeedPaywallTriggered event,
    Emitter<FeedState> emit,
  ) {
    if (state.isVideoUnlocked(event.index)) return;
    emit(state.copyWith(activePaywallIndex: () => event.index));
  }

  void _onPaywallDismissed(
    FeedPaywallDismissed event,
    Emitter<FeedState> emit,
  ) {
    final unlocked = Set<int>.from(state.unlockedVideos)..add(event.index);
    emit(state.copyWith(
      unlockedVideos: unlocked,
      activePaywallIndex: () => null,
    ));
  }
}
