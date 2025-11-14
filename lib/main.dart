import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/audio_service.dart';
import 'screens/music_player_screen.dart';
import 'theme/pastel_theme.dart';

void main() {
  runApp(
    Provider(
      create: (_) => AudioService(),
      child: const PastelAnimeMusicPlayer(),
    ),
  );
}

class PastelAnimeMusicPlayer extends StatelessWidget {
  const PastelAnimeMusicPlayer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: pastelAnimeTheme,
      home: const MusicPlayerScreen(),
    );
  }
}
