import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import '../services/audio_recorder_service.dart';

enum RecordingStatus { idle, recording, paused }

class RecordingState {
  final RecordingStatus status;
  final Duration elapsed;
  final double amplitude;

  const RecordingState({
    this.status = RecordingStatus.idle,
    this.elapsed = Duration.zero,
    this.amplitude = 0,
  });

  bool get isRecording => status == RecordingStatus.recording;
  bool get isPaused => status == RecordingStatus.paused;
  bool get isIdle => status == RecordingStatus.idle;

  RecordingState copyWith({
    RecordingStatus? status,
    Duration? elapsed,
    double? amplitude,
  }) {
    return RecordingState(
      status: status ?? this.status,
      elapsed: elapsed ?? this.elapsed,
      amplitude: amplitude ?? this.amplitude,
    );
  }
}

class RecorderNotifier extends Notifier<RecordingState> {
  final AudioRecorderService _service = AudioRecorderService();
  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSub;

  @override
  RecordingState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _amplitudeSub?.cancel();
      _service.dispose();
    });
    return const RecordingState();
  }

  Future<bool> checkPermission() async {
    return _service.hasPermission();
  }

  Future<void> startRecording(String outputPath) async {
    await _service.start(outputPath);
    state = state.copyWith(
      status: RecordingStatus.recording,
      elapsed: Duration.zero,
    );
    _startTimer();
    _startAmplitude();
  }

  Future<String?> stopRecording() async {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    final path = await _service.stop();
    state = state.copyWith(
      status: RecordingStatus.idle,
      amplitude: 0,
    );
    return path;
  }

  Future<void> pauseRecording() async {
    _timer?.cancel();
    await _service.pause();
    state = state.copyWith(status: RecordingStatus.paused);
  }

  Future<void> resumeRecording() async {
    await _service.resume();
    state = state.copyWith(status: RecordingStatus.recording);
    _startTimer();
    _startAmplitude();
  }

  Future<void> cancelRecording() async {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    await _service.cancel();
    state = const RecordingState();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.isRecording) {
        state = state.copyWith(
          elapsed: state.elapsed + const Duration(seconds: 1),
        );
      }
    });
  }

  void _startAmplitude() {
    _amplitudeSub?.cancel();
    _amplitudeSub = _service.amplitudeStream.listen((amp) {
      // amp.current is in dBFS (0 to -160). Normalize to 0..1.
      final normalized = ((amp.current + 60) / 60).clamp(0.0, 1.0);
      state = state.copyWith(amplitude: normalized);
    });
  }
}

final recorderProvider = NotifierProvider<RecorderNotifier, RecordingState>(
  RecorderNotifier.new,
);
