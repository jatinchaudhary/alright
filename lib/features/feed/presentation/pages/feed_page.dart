import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/video_repository.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/video_loading_placeholder.dart';
import 'video_player_view.dart';

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FeedBloc(repository: VideoRepository())
        ..add(const FeedStarted()),
      child: const _FeedBody(),
    );
  }
}

class _FeedBody extends StatefulWidget {
  const _FeedBody();

  @override
  State<_FeedBody> createState() => _FeedBodyState();
}

class _FeedBodyState extends State<_FeedBody> {
  late final PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: BlocBuilder<FeedBloc, FeedState>(
        buildWhen: (p, c) => p.status != c.status || p.videos != c.videos,
        builder: (context, state) {
          if (state.status != FeedStatus.loaded) {
            return const VideoLoadingPlaceholder();
          }
          return PageView.builder(
            controller: _pageCtrl,
            scrollDirection: Axis.vertical,
            physics: const ClampingScrollPhysics(),
            itemCount: state.videos.length,
            onPageChanged: (i) =>
                context.read<FeedBloc>().add(FeedPageChanged(i)),
            itemBuilder: (context, i) => VideoPlayerView(
              key: ValueKey(state.videos[i].id),
              index: i,
              video: state.videos[i],
            ),
          );
        },
      ),
    );
  }
}
