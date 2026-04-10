# Voxtral Voice Memo

A clean voice memo and meeting recorder app powered by [Mistral's Voxtral](https://mistral.ai) model family.

## Features

- **Record** voice memos with a live waveform visualizer
- **Transcribe** recordings on-demand via Voxtral Transcribe (`voxtral-mini-transcribe-2507`)
- **Read aloud** transcripts via Voxtral TTS (`voxtral-4b-tts-2603`) with 20 voice presets
- **Search** memos by title or transcript content
- **Dark / light** theme (Material 3, warm amber accent)
- Supports 9 languages with auto-detection

## Getting Started

### Prerequisites

- Flutter 3.19+
- A [Mistral API key](https://console.mistral.ai)

### Run

```bash
flutter pub get
flutter run
```

### Enter your API key

Open **Settings** (gear icon) and paste your Mistral API key. It is stored securely on-device using `flutter_secure_storage`.

## Project Structure

```
lib/
├── config/         # Theme
├── models/         # Memo, VoicePreset
├── providers/      # Riverpod state (memos, recorder, player, settings)
├── screens/        # Home, Record, MemoDetail, Settings
├── services/       # AudioRecorder, AudioPlayer, MistralApi, Database, FileService
└── widgets/        # MemoListTile, WaveformVisualizer, TranscriptCard, VoicePicker, PlaybackControls
```

## Tech Stack

| Concern | Package |
|---|---|
| State management | `flutter_riverpod` |
| Recording | `record` |
| Playback | `just_audio` |
| Database | `sqflite` |
| Secure storage | `flutter_secure_storage` |
| HTTP | `http` |
