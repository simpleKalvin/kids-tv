import 'video_model.dart';

/// 播放列表数据模型。
class PlaylistModel {
  const PlaylistModel({
    required this.id,
    required this.title,
    required this.videos,
    this.cover,
  });

  final String id;
  final String title;
  final List<VideoModel> videos;
  final String? cover;
}
