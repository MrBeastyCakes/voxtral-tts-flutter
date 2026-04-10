import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsState {
  final String? apiKey;
  final String defaultVoice;
  final String defaultLanguage;

  const SettingsState({
    this.apiKey,
    this.defaultVoice = 'casual_female',
    this.defaultLanguage = 'auto',
  });

  SettingsState copyWith({
    String? apiKey,
    String? defaultVoice,
    String? defaultLanguage,
    bool clearApiKey = false,
  }) {
    return SettingsState(
      apiKey: clearApiKey ? null : (apiKey ?? this.apiKey),
      defaultVoice: defaultVoice ?? this.defaultVoice,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<SettingsState> {
  static const _storage = FlutterSecureStorage();
  static const _keyApiKey = 'mistral_api_key';
  static const _keyDefaultVoice = 'default_voice';
  static const _keyDefaultLanguage = 'default_language';

  @override
  Future<SettingsState> build() async {
    final apiKey = await _storage.read(key: _keyApiKey);
    final voice = await _storage.read(key: _keyDefaultVoice);
    final language = await _storage.read(key: _keyDefaultLanguage);
    return SettingsState(
      apiKey: apiKey,
      defaultVoice: voice ?? 'casual_female',
      defaultLanguage: language ?? 'auto',
    );
  }

  Future<void> setApiKey(String key) async {
    await _storage.write(key: _keyApiKey, value: key);
    state = AsyncData(state.requireValue.copyWith(apiKey: key));
  }

  Future<void> clearApiKey() async {
    await _storage.delete(key: _keyApiKey);
    state = AsyncData(state.requireValue.copyWith(clearApiKey: true));
  }

  Future<void> setDefaultVoice(String voice) async {
    await _storage.write(key: _keyDefaultVoice, value: voice);
    state = AsyncData(state.requireValue.copyWith(defaultVoice: voice));
  }

  Future<void> setDefaultLanguage(String language) async {
    await _storage.write(key: _keyDefaultLanguage, value: language);
    state = AsyncData(state.requireValue.copyWith(defaultLanguage: language));
  }
}

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
