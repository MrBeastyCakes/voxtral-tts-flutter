import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/memo.dart';
import '../providers/recorder_provider.dart';
import '../providers/memo_list_provider.dart';
import '../providers/settings_provider.dart';
import '../services/file_service.dart';
import '../widgets/waveform_visualizer.dart';
import 'memo_detail_screen.dart';

class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  final FileService _fileService = FileService();
  String? _outputPath;
  DateTime? _startTime;

  @override
  void dispose() {
    // Cancel recording if user pops without saving
    final recorder = ref.read(recorderProvider.notifier);
    recorder.cancelRecording();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final hasPermission =
        await ref.read(recorderProvider.notifier).checkPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Microphone permission denied. Please grant it in Settings.'),
          ),
        );
      }
      return;
    }
    final id = const Uuid().v4();
    final path = await _fileService.newRecordingPath(id);
    _outputPath = path;
    _startTime = DateTime.now();
    await ref.read(recorderProvider.notifier).startRecording(path);
  }

  Future<void> _stopAndSave() async {
    final elapsed = ref.read(recorderProvider).elapsed;
    final path =
        await ref.read(recorderProvider.notifier).stopRecording();
    if (path == null || !mounted) return;

    final settings = ref.read(settingsProvider).valueOrNull;
    final id = const Uuid().v4();
    final title =
        'Memo — ${DateFormat('MMM d, yyyy').format(_startTime ?? DateTime.now())}';

    final memo = Memo(
      id: id,
      title: title,
      audioPath: path,
      voicePreset: settings?.defaultVoice ?? 'casual_female',
      createdAt: _startTime ?? DateTime.now(),
      duration: elapsed,
    );

    await ref.read(memoListProvider.notifier).addMemo(memo);

    if (mounted) {
      // Replace this route with the detail screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)),
      );
    }
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final recordState = ref.watch(recorderProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('New Recording'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Elapsed time
              Text(
                _formatDuration(recordState.elapsed),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      letterSpacing: 2,
                    ),
              ),

              const SizedBox(height: 32),

              // Waveform
              SizedBox(
                height: 80,
                child: WaveformVisualizer(
                  amplitude: recordState.amplitude,
                  isActive: recordState.isRecording,
                ),
              ),

              const SizedBox(height: 48),

              // Record / stop button
              GestureDetector(
                onTap: () {
                  if (recordState.isIdle) {
                    _startRecording();
                  } else {
                    _stopAndSave();
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: recordState.isIdle
                        ? cs.primary
                        : cs.error,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (recordState.isIdle ? cs.primary : cs.error)
                            .withAlpha(77),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    recordState.isIdle ? Icons.mic : Icons.stop,
                    color: recordState.isIdle
                        ? cs.onPrimary
                        : cs.onError,
                    size: 40,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                recordState.isIdle
                    ? 'Tap to record'
                    : recordState.isPaused
                        ? 'Paused — tap stop to save'
                        : 'Recording — tap to stop & save',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),

              const SizedBox(height: 32),

              // Pause / resume
              if (!recordState.isIdle)
                TextButton.icon(
                  onPressed: () {
                    if (recordState.isRecording) {
                      ref.read(recorderProvider.notifier).pauseRecording();
                    } else {
                      ref.read(recorderProvider.notifier).resumeRecording();
                    }
                  },
                  icon: Icon(
                    recordState.isRecording
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                  label: Text(
                      recordState.isRecording ? 'Pause' : 'Resume'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
