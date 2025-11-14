import 'dart:io';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  AudioPlayer get player => _player;

  /// Load specific music files
  Future<void> loadFiles(List<String> filePaths) async {
    try {
      if (filePaths.isEmpty) {
        print("No files provided");
        return;
      }

      final playlist = ConcatenatingAudioSource(
        children: filePaths.map((filePath) {
          final fileName = p.basenameWithoutExtension(filePath);
          return AudioSource.uri(
            Uri.file(filePath),
            tag: {'title': fileName, 'artist': 'Unknown Artist'},
          );
        }).toList(),
      );

      await _player.setAudioSource(playlist);
      await _player.play();
    } catch (e) {
      print("Error loading files: $e");
    }
  }

  /// Load all MP3s from a folder into a playlist
  Future<void> loadFolder(String folderPath) async {
    try {
      final dir = Directory(folderPath);
      if (!await dir.exists()) {
        print("Directory not found: $folderPath");
        return;
      }

      final files = dir
          .listSync()
          .where((f) => f.path.toLowerCase().endsWith(".mp3"))
          .toList();

      if (files.isEmpty) {
        print("No MP3 files found in folder");
        return;
      }

      final playlist = ConcatenatingAudioSource(
        children: files.map((f) {
          final fileName = p.basenameWithoutExtension(f.path);
          return AudioSource.uri(
            Uri.file(f.path),
            tag: {'title': fileName, 'artist': 'Unknown Artist'},
          );
        }).toList(),
      );

      await _player.setAudioSource(playlist);
      await _player.play();
    } catch (e) {
      print("Error loading folder: $e");
    }
  }

  void next() => _player.seekToNext();
  void previous() => _player.seekToPrevious();
  void pause() => _player.pause();
  void play() => _player.play();
  void stop() => _player.stop();
  void dispose() => _player.dispose();
}
