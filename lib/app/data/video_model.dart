/// 视频数据模型。
class VideoModel {
  const VideoModel({
    required this.id,
    required this.title,
    required this.assetPath,
    this.cover,
    this.durationSeconds,
  });

  final String id;
  final String title;
  final String assetPath;
  final String? cover;
  final int? durationSeconds;
}
