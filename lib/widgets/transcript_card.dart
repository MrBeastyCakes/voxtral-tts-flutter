import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/theme.dart';

class TranscriptCard extends StatelessWidget {
  final String transcript;
  const TranscriptCard({super.key, required this.transcript});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Copy button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: transcript));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transcript copied to clipboard.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy'),
          ),
        ),
        const SizedBox(height: 4),
        // Transcript text in a scrollable container
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: SingleChildScrollView(
            child: SelectableText(
              transcript,
              style: AppTheme.monoStyle(context),
            ),
          ),
        ),
      ],
    );
  }
}
