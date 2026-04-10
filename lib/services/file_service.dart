import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class FileService {
  Future<String> get _audioDir async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory(p.join(dir.path, 'audio'));
    if (!audioDir.existsSync()) {
      audioDir.createSync(recursive: true);
    }
    return audioDir.path;
  }

  Future<String> newRecordingPath(String id) async {
    final dir = await _audioDir;
    return p.join(dir, '$id.m4a');
  }

  Future<String> newTtsPath(String memoId) async {
    final dir = await _audioDir;
    return p.join(dir, '${memoId}_tts.mp3');
  }

  Future<void> saveBytesToFile(List<int> bytes, String path) async {
    final file = File(path);
    await file.writeAsBytes(bytes);
  }

  Future<void> deleteFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  bool fileExists(String? path) {
    if (path == null) return false;
    return File(path).existsSync();
  }
}
