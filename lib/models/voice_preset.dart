class VoicePreset {
  final String id;
  final String label;
  final String category;

  const VoicePreset({
    required this.id,
    required this.label,
    required this.category,
  });

  static const List<VoicePreset> all = [
    VoicePreset(id: 'casual_female', label: 'Casual Female', category: 'Casual'),
    VoicePreset(id: 'casual_male', label: 'Casual Male', category: 'Casual'),
    VoicePreset(id: 'neutral_female', label: 'Neutral Female', category: 'Neutral'),
    VoicePreset(id: 'neutral_male', label: 'Neutral Male', category: 'Neutral'),
    VoicePreset(id: 'expressive_female', label: 'Expressive Female', category: 'Expressive'),
    VoicePreset(id: 'expressive_male', label: 'Expressive Male', category: 'Expressive'),
    VoicePreset(id: 'calm_female', label: 'Calm Female', category: 'Calm'),
    VoicePreset(id: 'calm_male', label: 'Calm Male', category: 'Calm'),
    VoicePreset(id: 'energetic_female', label: 'Energetic Female', category: 'Energetic'),
    VoicePreset(id: 'energetic_male', label: 'Energetic Male', category: 'Energetic'),
    VoicePreset(id: 'american_female', label: 'American Female', category: 'American'),
    VoicePreset(id: 'american_male', label: 'American Male', category: 'American'),
    VoicePreset(id: 'british_female', label: 'British Female', category: 'British'),
    VoicePreset(id: 'british_male', label: 'British Male', category: 'British'),
    VoicePreset(id: 'french_female', label: 'French Female', category: 'French'),
    VoicePreset(id: 'french_male', label: 'French Male', category: 'French'),
    VoicePreset(id: 'southern_female', label: 'Southern Female', category: 'Regional'),
    VoicePreset(id: 'southern_male', label: 'Southern Male', category: 'Regional'),
    VoicePreset(id: 'storyteller_female', label: 'Storyteller Female', category: 'Storyteller'),
    VoicePreset(id: 'storyteller_male', label: 'Storyteller Male', category: 'Storyteller'),
  ];

  static VoicePreset? findById(String id) {
    try {
      return all.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }
}
