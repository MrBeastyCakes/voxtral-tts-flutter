class Memo {
  final String id;
  String title;
  final String audioPath;
  String? transcript;
  String? ttsAudioPath;
  String? detectedLanguage;
  String voicePreset;
  final DateTime createdAt;
  final Duration duration;

  Memo({
    required this.id,
    required this.title,
    required this.audioPath,
    this.transcript,
    this.ttsAudioPath,
    this.detectedLanguage,
    this.voicePreset = 'casual_female',
    required this.createdAt,
    required this.duration,
  });

  Memo copyWith({
    String? title,
    String? transcript,
    String? ttsAudioPath,
    String? detectedLanguage,
    String? voicePreset,
  }) {
    return Memo(
      id: id,
      title: title ?? this.title,
      audioPath: audioPath,
      transcript: transcript ?? this.transcript,
      ttsAudioPath: ttsAudioPath ?? this.ttsAudioPath,
      detectedLanguage: detectedLanguage ?? this.detectedLanguage,
      voicePreset: voicePreset ?? this.voicePreset,
      createdAt: createdAt,
      duration: duration,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'audioPath': audioPath,
      'transcript': transcript,
      'ttsAudioPath': ttsAudioPath,
      'detectedLanguage': detectedLanguage,
      'voicePreset': voicePreset,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'durationMs': duration.inMilliseconds,
    };
  }

  factory Memo.fromMap(Map<String, dynamic> map) {
    return Memo(
      id: map['id'] as String,
      title: map['title'] as String,
      audioPath: map['audioPath'] as String,
      transcript: map['transcript'] as String?,
      ttsAudioPath: map['ttsAudioPath'] as String?,
      detectedLanguage: map['detectedLanguage'] as String?,
      voicePreset: (map['voicePreset'] as String?) ?? 'casual_female',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      duration: Duration(milliseconds: map['durationMs'] as int),
    );
  }
}
