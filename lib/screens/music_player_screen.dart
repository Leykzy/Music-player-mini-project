import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';
import '../theme/pastel_theme.dart';
import '../widgets/player_controls.dart';

class MusicPlayerScreen extends StatefulWidget {
  const MusicPlayerScreen({Key? key}) : super(key: key);

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioService = context.watch<AudioService>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              PastelAnimeTheme.lavender,
              PastelAnimeTheme.mintGreen,
              PastelAnimeTheme.peach,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 20.0,
            ),
            child: Column(
              children: [
                // Header with decorative hearts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDecorativeHeart(size: 24),
                    const Text(
                      '♪ Music Player ♪',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: PastelAnimeTheme.hotPink,
                        letterSpacing: 1.5,
                      ),
                    ),
                    _buildDecorativeHeart(size: 24),
                  ],
                ),

                const Spacer(),

                // Album Art with decorative elements
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background glow
                    Container(
                      height: 280,
                      width: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: PastelAnimeTheme.skyBlue.withOpacity(0.4),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    // Main album art
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        height: 260,
                        width: 260,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              PastelAnimeTheme.skyBlue,
                              PastelAnimeTheme.lavender,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(35),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: PastelAnimeTheme.midnightBlue.withOpacity(
                                0.2,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: StreamBuilder<PlayerState>(
                          stream: audioService.player.playerStateStream,
                          builder: (context, snapshot) {
                            final isPlaying = snapshot.data?.playing ?? false;
                            return Icon(
                              isPlaying
                                  ? Icons.music_note
                                  : Icons.music_note_outlined,
                              size: 120,
                              color: Colors.white,
                            );
                          },
                        ),
                      ),
                    ),
                    // Decorative hearts around album
                    Positioned(
                      top: 10,
                      right: 20,
                      child: _buildDecorativeHeart(size: 32),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 10,
                      child: _buildDecorativeHeart(size: 28),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Song Title + Artist with decorative box
                StreamBuilder<SequenceState?>(
                  stream: audioService.player.sequenceStateStream,
                  builder: (context, snapshot) {
                    final currentSource = snapshot.data?.currentSource;
                    if (currentSource == null) {
                      return _buildSongInfo(
                        "No Song Loaded",
                        "Pick a song to start ♡",
                      );
                    }

                    final tag = currentSource.tag as Map<String, dynamic>?;
                    final title = tag?['title'] ?? "Unknown Title";
                    final artist = tag?['artist'] ?? "Unknown Artist";

                    return _buildSongInfo(title, artist);
                  },
                ),

                const SizedBox(height: 30),

                // Progress bar
                StreamBuilder<Duration>(
                  stream: audioService.player.positionStream,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;
                    final duration =
                        audioService.player.duration ?? Duration.zero;

                    return Column(
                      children: [
                        SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 16,
                            ),
                            activeTrackColor: PastelAnimeTheme.hotPink,
                            inactiveTrackColor: Colors.white.withOpacity(0.3),
                            thumbColor: PastelAnimeTheme.hotPink,
                            overlayColor: PastelAnimeTheme.hotPink.withOpacity(
                              0.2,
                            ),
                          ),
                          child: Slider(
                            value: position.inSeconds.toDouble(),
                            max: duration.inSeconds.toDouble().clamp(
                              1.0,
                              double.infinity,
                            ),
                            onChanged: (value) {
                              audioService.player.seek(
                                Duration(seconds: value.toInt()),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(position),
                                style: const TextStyle(
                                  color: PastelAnimeTheme.midnightBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                _formatDuration(duration),
                                style: const TextStyle(
                                  color: PastelAnimeTheme.midnightBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Player Controls
                PlayerControls(player: audioService.player),

                const Spacer(),

                // Pick Music Button with cute styling
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        PastelAnimeTheme.hotPink,
                        PastelAnimeTheme.lavender,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: PastelAnimeTheme.hotPink.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      FilePickerResult? result = await FilePicker.platform
                          .pickFiles(type: FileType.audio, allowMultiple: true);

                      if (result != null && result.files.isNotEmpty) {
                        final filePaths = result.files
                            .where((file) => file.path != null)
                            .map((file) => file.path!)
                            .toList();

                        if (filePaths.isNotEmpty) {
                          await audioService.loadFiles(filePaths);
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    icon: const Icon(
                      Icons.music_note,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: const Text(
                      "Pick Music Files ♡",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: PastelAnimeTheme.hotPink.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: PastelAnimeTheme.midnightBlue,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 16,
              color: PastelAnimeTheme.hotPink,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDecorativeHeart({required double size}) {
    return Icon(
      Icons.favorite,
      color: PastelAnimeTheme.hotPink.withOpacity(0.6),
      size: size,
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
