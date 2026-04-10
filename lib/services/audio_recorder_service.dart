import 'package:record/record.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();

  Stream<Amplitude>? _amplitudeStream;

  Stream<Amplitude> get amplitudeStream {
    _amplitudeStream ??= _recorder.onAmplitudeChanged(
      const Duration(milliseconds: 80),
    );
    return _amplitudeStream!;
  }

  Future<bool> hasPermission() async {
    return _recorder.hasPermission();
  }

  Future<void> start(String outputPath) async {
    const config = RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      sampleRate: 44100,
    );
    await _recorder.start(config, path: outputPath);
  }

  Future<String?> stop() async {
    return _recorder.stop();
  }

  Future<void> pause() async {
    await _recorder.pause();
  }

  Future<void> resume() async {
    await _recorder.resume();
  }

  Future<bool> isRecording() async {
    return _recorder.isRecording();
  }

  Future<bool> isPaused() async {
    return _recorder.isPaused();
  }

  Future<void> cancel() async {
    await _recorder.cancel();
  }

  void dispose() {
    _recorder.dispose();
  }
}
