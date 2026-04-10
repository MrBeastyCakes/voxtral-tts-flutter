import 'package:flutter/material.dart';
import '../models/voice_preset.dart';

class VoicePicker extends StatelessWidget {
  final VoicePreset selected;
  final ValueChanged<VoicePreset> onChanged;

  const VoicePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selected.id,
      decoration: const InputDecoration(
        labelText: 'Voice',
        prefixIcon: Icon(Icons.record_voice_over_outlined),
        isDense: true,
      ),
      items: VoicePreset.all
          .map(
            (v) => DropdownMenuItem(
              value: v.id,
              child: Text(v.label),
            ),
          )
          .toList(),
      onChanged: (id) {
        if (id != null) {
          final preset = VoicePreset.findById(id);
          if (preset != null) onChanged(preset);
        }
      },
    );
  }
}
