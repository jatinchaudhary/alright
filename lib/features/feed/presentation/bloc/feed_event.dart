import 'package:equatable/equatable.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

final class FeedStarted extends FeedEvent {
  const FeedStarted();
}

final class FeedPageChanged extends FeedEvent {
  const FeedPageChanged(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class FeedVideoLiked extends FeedEvent {
  const FeedVideoLiked(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class FeedPaywallTriggered extends FeedEvent {
  const FeedPaywallTriggered(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class FeedPaywallDismissed extends FeedEvent {
  const FeedPaywallDismissed(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}
