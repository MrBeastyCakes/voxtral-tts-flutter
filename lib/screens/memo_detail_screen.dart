import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memo.dart';
import '../models/voice_preset.dart';
import '../providers/memo_list_provider.dart';
import '../providers/settings_provider.dart';
import '../services/mistral_api_service.dart';
import '../services/file_service.dart';
import '../widgets/transcript_card.dart';
import '../widgets/voice_picker.dart';
import '../widgets/playback_controls.dart';

class MemoDetailScreen extends ConsumerStatefulWidget {
  final Memo memo;
  const MemoDetailScreen({super.key, required this.memo});

  @override
  ConsumerState<MemoDetailScreen> createState() => _MemoDetailScreenState();
}

class _MemoDetailScreenState extends ConsumerState<MemoDetailScreen> {
  late Memo _memo;
  bool _transcribing = false;
  bool _synthesizing = false;
  String? _transcribeError;
  String? _ttsError;
  late TextEditingController _titleController;
  bool _editingTitle = false;

  @override
  void initState() {
    super.initState();
    _memo = widget.memo;
    _titleController = TextEditingController(text: _memo.title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String? get _apiKey =>
      ref.read(settingsProvider).valueOrNull?.apiKey;

  Future<void> _transcribe() async {
    final apiKey = _apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      _showNoApiKeySnackbar();
      return;
    }
    final language =
        ref.read(settingsProvider).valueOrNull?.defaultLanguage;

    setState(() {
      _transcribing = true;
      _transcribeError = null;
    });
    try {
      final service = MistralApiService(apiKey: apiKey);
      final result = await service.transcribeAudio(
        _memo.audioPath,
        languageHint:
            language == 'auto' || language == null ? null : language,
      );
      final updated = _memo.copyWith(
        transcript: result.text,
        detectedLanguage: result.language,
      );
      await ref.read(memoListProvider.notifier).updateMemo(updated);
      if (mounted) setState(() => _memo = updated);
    } on MistralApiException catch (e) {
      if (mounted) {
        setState(() => _transcribeError = e.message);
        _showError('Transcription failed: ${e.message}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _transcribeError = e.toString());
        _showError('Transcription failed: $e');
      }
    } finally {
      if (mounted) setState(() => _transcribing = false);
    }
  }

  Future<void> _readAloud() async {
    final apiKey = _apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      _showNoApiKeySnackbar();
      return;
    }
    final transcript = _memo.transcript;
    if (transcript == null || transcript.isEmpty) return;

    // If cached TTS audio exists, just play it
    final fileService = ref.read(fileServiceProvider);
    if (_memo.ttsAudioPath != null &&
        fileService.fileExists(_memo.ttsAudioPath)) {
      return; // playback_controls handle it
    }

    setState(() {
      _synthesizing = true;
      _ttsError = null;
    });
    try {
      final service = MistralApiService(apiKey: apiKey);
      final bytes = await service.synthesizeSpeech(
        transcript,
        voice: _memo.voicePreset,
      );
      final ttsPath = await fileService.newTtsPath(_memo.id);
      await fileService.saveBytesToFile(bytes, ttsPath);
      final updated = _memo.copyWith(ttsAudioPath: ttsPath);
      await ref.read(memoListProvider.notifier).updateMemo(updated);
      if (mounted) setState(() => _memo = updated);
    } on MistralApiException catch (e) {
      if (mounted) {
        setState(() => _ttsError = e.message);
        _showError('TTS failed: ${e.message}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _ttsError = e.toString());
        _showError('TTS failed: $e');
      }
    } finally {
      if (mounted) setState(() => _synthesizing = false);
    }
  }

  Future<void> _saveTitle() async {
    final newTitle = _titleController.text.trim();
    if (newTitle.isEmpty || newTitle == _memo.title) {
      setState(() => _editingTitle = false);
      return;
    }
    final updated = _memo.copyWith(title: newTitle);
    await ref.read(memoListProvider.notifier).updateMemo(updated);
    if (mounted) setState(() {
      _memo = updated;
      _editingTitle = false;
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }

  void _showNoApiKeySnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Add your Mistral API key in Settings first.'),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: () => Navigator.pushNamed(context, '/settings'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fileService = ref.watch(fileServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: _editingTitle
            ? TextField(
                controller: _titleController,
                autofocus: true,
                style: Theme.of(context).textTheme.titleMedium,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: (_) => _saveTitle(),
              )
            : GestureDetector(
                onTap: () => setState(() => _editingTitle = true),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _memo.title,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit_outlined,
                        size: 16, color: cs.onSurfaceVariant),
                  ],
                ),
              ),
        actions: [
          if (_editingTitle)
            TextButton(
              onPressed: _saveTitle,
              child: const Text('Save'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language badge
          if (_memo.detectedLanguage != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar:
                    const Icon(Icons.language, size: 16),
                label: Text(_memo.detectedLanguage!.toUpperCase()),
                visualDensity: VisualDensity.compact,
              ),
            ),
          if (_memo.detectedLanguage != null) const SizedBox(height: 8),

          // Original audio
          _SectionCard(
            title: 'Original Recording',
            icon: Icons.mic_none,
            child: PlaybackControls(audioPath: _memo.audioPath),
          ),

          const SizedBox(height: 16),

          // Transcript
          _SectionCard(
            title: 'Transcript',
            icon: Icons.article_outlined,
            child: _memo.transcript != null
                ? TranscriptCard(transcript: _memo.transcript!)
                : _transcribing
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Transcription not yet generated.',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: _transcribe,
                              icon: const Icon(Icons.transcribe),
                              label: const Text('Transcribe'),
                            ),
                          ],
                        ),
                      ),
          ),

          const SizedBox(height: 16),

          // TTS
          _SectionCard(
            title: 'Read Aloud',
            icon: Icons.volume_up_outlined,
            child: _memo.transcript == null
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Transcribe the memo first.',
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VoicePicker(
                        selected: VoicePreset.findById(_memo.voicePreset) ??
                            VoicePreset.all.first,
                        onChanged: (preset) async {
                          final updated =
                              _memo.copyWith(voicePreset: preset.id);
                          await ref
                              .read(memoListProvider.notifier)
                              .updateMemo(updated);
                          if (mounted) setState(() => _memo = updated);
                        },
                      ),
                      const SizedBox(height: 12),
                      if (_memo.ttsAudioPath != null &&
                          fileService.fileExists(_memo.ttsAudioPath))
                        PlaybackControls(audioPath: _memo.ttsAudioPath!)
                      else
                        _synthesizing
                            ? const Center(
                                child: Padding(
                                  padding:
                                      EdgeInsets.symmetric(vertical: 16),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : FilledButton.icon(
                                onPressed: _readAloud,
                                icon: const Icon(Icons.volume_up),
                                label: const Text('Generate & Play'),
                              ),
                      if (_ttsError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton.icon(
                            onPressed: _readAloud,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
