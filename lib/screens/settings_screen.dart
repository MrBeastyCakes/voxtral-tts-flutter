import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/voice_preset.dart';
import '../providers/settings_provider.dart';

const _supportedLanguages = [
  ('auto', 'Auto-detect'),
  ('en', 'English'),
  ('fr', 'French'),
  ('de', 'German'),
  ('es', 'Spanish'),
  ('it', 'Italian'),
  ('pt', 'Portuguese'),
  ('nl', 'Dutch'),
  ('ja', 'Japanese'),
  ('zh', 'Chinese'),
];

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider).valueOrNull;
    _apiKeyController =
        TextEditingController(text: settings?.apiKey ?? '');
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // API Key Section
            _SettingsSection(
              title: 'Mistral API',
              children: [
                TextFormField(
                  controller: _apiKeyController,
                  obscureText: _obscureKey,
                  decoration: InputDecoration(
                    labelText: 'API Key',
                    hintText: 'sk-…',
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(_obscureKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscureKey = !_obscureKey),
                        ),
                        IconButton(
                          icon: const Icon(Icons.save_outlined),
                          tooltip: 'Save key',
                          onPressed: () {
                            final key = _apiKeyController.text.trim();
                            if (key.isNotEmpty) {
                              ref
                                  .read(settingsProvider.notifier)
                                  .setApiKey(key);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('API key saved.')),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (settings.apiKey != null && settings.apiKey!.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        ref.read(settingsProvider.notifier).clearApiKey();
                        _apiKeyController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('API key cleared.')),
                        );
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Clear key'),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // TTS Voice
            _SettingsSection(
              title: 'Text-to-Speech',
              children: [
                DropdownButtonFormField<String>(
                  value: settings.defaultVoice,
                  decoration: const InputDecoration(labelText: 'Default Voice'),
                  items: VoicePreset.all
                      .map(
                        (v) => DropdownMenuItem(
                          value: v.id,
                          child: Text(v.label),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .setDefaultVoice(v);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Language
            _SettingsSection(
              title: 'Transcription',
              children: [
                DropdownButtonFormField<String>(
                  value: settings.defaultLanguage,
                  decoration:
                      const InputDecoration(labelText: 'Default Language'),
                  items: _supportedLanguages
                      .map(
                        (l) => DropdownMenuItem(
                          value: l.$1,
                          child: Text(l.$2),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref
                          .read(settingsProvider.notifier)
                          .setDefaultLanguage(v);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About
            _SettingsSection(
              title: 'About',
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Voxtral Voice Memo'),
                  subtitle:
                      const Text('Powered by Mistral Voxtral models'),
                  trailing: const Text('v1.0.0'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}
