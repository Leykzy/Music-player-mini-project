import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class PlayerControls extends StatelessWidget {
  final AudioPlayer player;
  const PlayerControls({Key? key, required this.player}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: const Icon(Icons.skip_previous, size: 40),
          onPressed: () {
            player.seekToPrevious();
          },
        ),
        StreamBuilder<PlayerState>(
          stream: player.playerStateStream,
          builder: (context, snapshot) {
            final state = snapshot.data;
            final isPlaying = state?.playing ?? false;

            if (isPlaying) {
              return IconButton(
                icon: const Icon(Icons.pause, size: 40),
                onPressed: player.pause,
              );
            } else {
              return IconButton(
                icon: const Icon(Icons.play_arrow, size: 40),
                onPressed: player.play,
              );
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.skip_next, size: 40),
          onPressed: () {
            player.seekToNext();
          },
        ),
      ],
    );
  }
}