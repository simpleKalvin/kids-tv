import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// 播放器抽象接口，封装 media_kit Player 便于测试注入 fake。
///
/// PlaybackController 只依赖此接口，不直接持有 media_kit Player。
abstract class MediaPlayer {
  /// 打开资源（assetPath 用 asset:// scheme）。
  Future<void> open(String assetPath);

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);

  /// 当前播放位置流（驱动 midroll 检查 + 时长统计）。
  Stream<Duration> get positionStream;

  /// 播放完成流（单段播完触发）。
  Stream<bool> get completedStream;

  /// 总时长流。
  Stream<Duration> get durationStream;

  /// 当前位置/总时长/是否在播（同步读）。
  Duration get position;
  Duration get duration;
  bool get isPlaying;

  void dispose();
}

/// media_kit Player 的适配实现。
class MediaKitPlayer implements MediaPlayer {
  MediaKitPlayer() : _player = Player();

  final Player _player;

  /// Task 7 需要此 getter 来构造 media_kit 的 [VideoController]。
  Player get kitPlayer => _player;

  @override
  Future<void> open(String assetPath) async {
    await _player.open(Media('asset://$assetPath'));
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Stream<Duration> get positionStream => _player.stream.position;

  @override
  Stream<bool> get completedStream => _player.stream.completed;

  @override
  Stream<Duration> get durationStream => _player.stream.duration;

  @override
  Duration get position => _player.state.position;

  @override
  Duration get duration => _player.state.duration;

  @override
  bool get isPlaying => _player.state.playing;

  @override
  void dispose() => _player.dispose();
}

/// 测试用 fake：用 StreamController 模拟播放事件。
class FakePlayer implements MediaPlayer {
  FakePlayer({this.duration = const Duration(seconds: 10)});

  @override
  final Duration duration;
  final StreamController<Duration> _posCtrl =
      StreamController<Duration>.broadcast();
  final StreamController<bool> _completedCtrl =
      StreamController<bool>.broadcast();
  final StreamController<Duration> _durationCtrl =
      StreamController<Duration>.broadcast();

  String? currentAsset;
  bool _playing = false;
  Duration _position = Duration.zero;
  final List<Duration> seeks = [];

  /// 测试驱动：模拟进度推进。
  void emitPosition(Duration p) {
    _position = p;
    _posCtrl.add(p);
  }

  /// 测试驱动：模拟单段播完。
  void emitCompleted() => _completedCtrl.add(true);

  @override
  Future<void> open(String assetPath) async {
    currentAsset = assetPath;
    _position = Duration.zero;
    _durationCtrl.add(duration);
  }

  @override
  Future<void> play() async => _playing = true;
  @override
  Future<void> pause() async => _playing = false;
  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    _position = position;
  }

  @override
  Stream<Duration> get positionStream => _posCtrl.stream;
  @override
  Stream<bool> get completedStream => _completedCtrl.stream;
  @override
  Stream<Duration> get durationStream => _durationCtrl.stream;
  @override
  Duration get position => _position;
  @override
  bool get isPlaying => _playing;

  @override
  void dispose() {
    _posCtrl.close();
    _completedCtrl.close();
    _durationCtrl.close();
  }
}
