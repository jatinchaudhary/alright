import '../models/video_item.dart';

class VideoRepository {
  List<VideoItem> getVideos() {
    return const [
      VideoItem(
        id: '1',
        assetPath: 'assets/sample1.mp4',
        title: 'The Last Confession',
        episodeInfo: 'Episode 1 \u2022 Season 1',
      ),
      VideoItem(
        id: '2',
        assetPath: 'assets/sample2.mp4',
        title: 'Midnight Shadows',
        episodeInfo: 'Episode 2 \u2022 Season 1',
      ),
      VideoItem(
        id: '3',
        assetPath: 'assets/sample3.mp4',
        title: 'Whispered Secrets',
        episodeInfo: 'Episode 3 \u2022 Season 1',
      ),
      VideoItem(
        id: '4',
        assetPath: 'assets/sample4.mp4',
        title: 'Breaking Point',
        episodeInfo: 'Episode 4 \u2022 Season 1',
      ),
    ];
  }
}
