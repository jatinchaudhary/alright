import 'package:equatable/equatable.dart';

class VideoItem extends Equatable {
  const VideoItem({
    required this.id,
    required this.assetPath,
    required this.title,
    required this.episodeInfo,
  });

  final String id;
  final String assetPath;
  final String title;
  final String episodeInfo;

  @override
  List<Object?> get props => [id, assetPath, title, episodeInfo];
}
