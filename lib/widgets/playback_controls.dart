import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../providers/player_provider.dart';

// Each PlaybackControls uses its own player instance via a family provider
final _localPlayerProvider = NotifierProvider.family
    .autoDispose<_LocalPlayerNotifier, PlayerState, String>(
  _LocalPlayerNotifier.new,
);

class _LocalPlayerNotifier
    extends FamilyAutoDisposeNotifier<PlayerState, String> {
  late PlayerNotifier _notifier;

  @override
  PlayerState build(String arg) {
    // arg is the audio path
    _notifier = ref.watch(playerProvider.notifier);
    ref.onDispose(() => _notifier.stop());
    // Load on first build
    Future.microtask(() async {
      await _notifier.stop();
      await _notifier.load(arg);
    });
    return const PlayerState();
  }
}

class PlaybackControls extends ConsumerStatefulWidget {
  final String audioPath;
  const PlaybackControls({super.key, required this.audioPath});

  @override
  ConsumerState<PlaybackControls> createState() => _PlaybackControlsState();
}

class _PlaybackControlsState extends ConsumerState<PlaybackControls> {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadAudio();
  }

  Future<void> _loadAudio() async {
    try {
      await ref.read(playerProvider.notifier).load(widget.audioPath);
      if (mounted) setState(() => _loaded = true);
    } catch (_) {
      // handled by error state
    }
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerProvider);
    final cs = Theme.of(context).colorScheme;

    final isCompleted =
        playerState.processingState == ProcessingState.completed;

    if (!_loaded &&
        playerState.processingState == ProcessingState.idle &&
        playerState.currentPath != widget.audioPath) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Column(
      children: [
        // Seek bar
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape:
                const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: playerState.progress,
            onChanged: (v) {
              final d = playerState.duration;
              if (d != null) {
                ref.read(playerProvider.notifier).seek(
                      Duration(
                          milliseconds: (v * d.inMilliseconds).round()),
                    );
              }
            },
          ),
        ),

        // Time labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(playerState.position),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: cs.onSurfaceVariant,
                    ),
              ),
              Text(
                playerState.duration != null
                    ? _formatDuration(playerState.duration!)
                    : '--:--',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Controls row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Speed selector
            _SpeedButton(
              speed: playerState.speed,
              onChanged: (s) =>
                  ref.read(playerProvider.notifier).setSpeed(s),
            ),
            const SizedBox(width: 16),

            // Skip back 10s
            IconButton(
              icon: const Icon(Icons.replay_10),
              iconSize: 32,
              onPressed: () {
                final pos = playerState.position -
                    const Duration(seconds: 10);
                ref.read(playerProvider.notifier).seek(
                      pos < Duration.zero ? Duration.zero : pos,
                    );
              },
            ),

            // Play / pause
            FilledButton(
              style: FilledButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(12),
              ),
              onPressed: () {
                if (isCompleted) {
                  ref
                      .read(playerProvider.notifier)
                      .seek(Duration.zero);
                  ref.read(playerProvider.notifier).play();
                } else {
                  ref.read(playerProvider.notifier).toggle();
                }
              },
              child: Icon(
                isCompleted || !playerState.playing
                    ? Icons.play_arrow
                    : Icons.pause,
                size: 28,
              ),
            ),

            // Skip forward 10s
            IconButton(
              icon: const Icon(Icons.forward_10),
              iconSize: 32,
              onPressed: () {
                final d = playerState.duration;
                if (d == null) return;
                final pos = playerState.position +
                    const Duration(seconds: 10);
                ref.read(playerProvider.notifier).seek(
                      pos > d ? d : pos,
                    );
              },
            ),

            const SizedBox(width: 16),
            const SizedBox(width: 48), // balance the speed button
          ],
        ),
      ],
    );
  }
}

class _SpeedButton extends StatelessWidget {
  final double speed;
  final ValueChanged<double> onChanged;

  const _SpeedButton({required this.speed, required this.onChanged});

  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      initialValue: speed,
      onSelected: onChanged,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${speed}x',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
      itemBuilder: (_) => _speeds
          .map(
            (s) => PopupMenuItem(
              value: s,
              child: Text('${s}x'),
            ),
          )
          .toList(),
    );
  }
}
