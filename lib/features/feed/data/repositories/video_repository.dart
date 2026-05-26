import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../models/video_item.dart';

class VideoRepository {
  List<VideoItem> getVideos() {
    return const [
      VideoItem(
        id: '1',
        assetPath: AppAssets.sample1,
        title: AppStrings.videoTitle1,
        episodeInfo: AppStrings.episodeInfo1,
      ),
      VideoItem(
        id: '2',
        assetPath: AppAssets.sample2,
        title: AppStrings.videoTitle2,
        episodeInfo: AppStrings.episodeInfo2,
      ),
      VideoItem(
        id: '3',
        assetPath: AppAssets.sample3,
        title: AppStrings.videoTitle3,
        episodeInfo: AppStrings.episodeInfo3,
      ),
      VideoItem(
        id: '4',
        assetPath: AppAssets.sample4,
        title: AppStrings.videoTitle4,
        episodeInfo: AppStrings.episodeInfo4,
      ),
    ];
  }
}
