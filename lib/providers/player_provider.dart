import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_player_service.dart';

class PlayerState {
  final bool playing;
  final Duration position;
  final Duration? duration;
  final double speed;
  final String? currentPath;
  final ProcessingState processingState;

  const PlayerState({
    this.playing = false,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.currentPath,
    this.processingState = ProcessingState.idle,
  });

  double get progress {
    final d = duration;
    if (d == null || d.inMilliseconds == 0) return 0;
    return (position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
  }

  PlayerState copyWith({
    bool? playing,
    Duration? position,
    Duration? duration,
    double? speed,
    String? currentPath,
    ProcessingState? processingState,
  }) {
    return PlayerState(
      playing: playing ?? this.playing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      currentPath: currentPath ?? this.currentPath,
      processingState: processingState ?? this.processingState,
    );
  }
}

class PlayerNotifier extends Notifier<PlayerState> {
  final AudioPlayerService _service = AudioPlayerService();

  @override
  PlayerState build() {
    ref.onDispose(_service.dispose);

    _service.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });
    _service.durationStream.listen((dur) {
      state = state.copyWith(duration: dur);
    });
    _service.playerStateStream.listen((ps) {
      state = state.copyWith(
        playing: ps.playing,
        processingState: ps.processingState,
      );
    });
    _service.speedStream.listen((s) {
      state = state.copyWith(speed: s);
    });

    return const PlayerState();
  }

  Future<void> load(String path) async {
    await _service.setFilePath(path);
    state = state.copyWith(currentPath: path, position: Duration.zero);
  }

  Future<void> play() async => _service.play();
  Future<void> pause() async => _service.pause();
  Future<void> seek(Duration position) async => _service.seek(position);
  Future<void> stop() async => _service.stop();

  Future<void> setSpeed(double speed) async {
    await _service.setSpeed(speed);
  }

  Future<void> toggle() async {
    if (state.playing) {
      await _service.pause();
    } else {
      await _service.play();
    }
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(
  PlayerNotifier.new,
);
