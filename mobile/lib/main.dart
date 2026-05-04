import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'config/environment.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.wannabeats.playback',
    androidNotificationChannelName: 'WannaBeats Playback',
    androidNotificationOngoing: true,
  );
  await Environment.load();
  runApp(
    const ProviderScope(
      child: WannaBeatsApp(),
    ),
  );
}
