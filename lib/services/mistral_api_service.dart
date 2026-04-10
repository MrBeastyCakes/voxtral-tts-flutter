import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';

class MistralApiException implements Exception {
  final String message;
  final int? statusCode;
  MistralApiException(this.message, {this.statusCode});

  @override
  String toString() => 'MistralApiException: $message (HTTP $statusCode)';
}

class TranscriptionResult {
  final String text;
  final String? language;

  const TranscriptionResult({required this.text, this.language});
}

class MistralApiService {
  static const _baseUrl = 'https://api.mistral.ai/v1';
  static const _transcribeModel = 'voxtral-mini-transcribe-2507';
  static const _ttsModel = 'voxtral-4b-tts-2603';

  final String apiKey;

  MistralApiService({required this.apiKey});

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $apiKey',
      };

  Future<TranscriptionResult> transcribeAudio(
    String audioFilePath, {
    String? languageHint,
  }) async {
    final file = File(audioFilePath);
    if (!file.existsSync()) {
      throw MistralApiException('Audio file not found: $audioFilePath');
    }

    final mimeType =
        lookupMimeType(audioFilePath) ?? 'audio/m4a';

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/audio/transcriptions'),
    )
      ..headers.addAll(_headers)
      ..fields['model'] = _transcribeModel
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          audioFilePath,
          contentType: _parseMimeType(mimeType),
        ),
      );

    if (languageHint != null && languageHint != 'auto') {
      request.fields['language'] = languageHint;
    }

    final streamedResponse = await request.send().timeout(
          const Duration(seconds: 120),
        );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw MistralApiException(
        _parseError(response.body),
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return TranscriptionResult(
      text: json['text'] as String? ?? '',
      language: json['language'] as String?,
    );
  }

  Future<List<int>> synthesizeSpeech(
    String text, {
    required String voice,
    String responseFormat = 'mp3',
    String? referenceAudioBase64,
  }) async {
    final body = <String, dynamic>{
      'model': _ttsModel,
      'input': text,
      'response_format': responseFormat,
    };

    if (referenceAudioBase64 != null) {
      body['voice'] = {'reference_audio': referenceAudioBase64};
    } else {
      body['voice'] = voice;
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/audio/speech'),
      headers: {
        ..._headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 120));

    if (response.statusCode != 200) {
      throw MistralApiException(
        _parseError(response.body),
        statusCode: response.statusCode,
      );
    }

    return response.bodyBytes;
  }

  String _parseError(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = json['error'];
      if (error is Map) return error['message'] as String? ?? body;
      return json['message'] as String? ?? body;
    } catch (_) {
      return body.isNotEmpty ? body : 'Unknown error';
    }
  }

  // ignore: deprecated_member_use
  http.MediaType _parseMimeType(String mimeType) {
    final parts = mimeType.split('/');
    return http.MediaType(parts[0], parts.length > 1 ? parts[1] : '*');
  }
}
