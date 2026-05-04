import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'config/router.dart';
import 'services/auth_bootstrap_service.dart';
import 'services/app_lifecycle_manager.dart';
import 'services/audio_session_manager.dart';

final _log = Logger();

/// WannaBeats main app widget - handles auth bootstrap and app lifecycle
class WannaBeatsApp extends ConsumerStatefulWidget {
  const WannaBeatsApp({super.key});

  @override
  ConsumerState<WannaBeatsApp> createState() => _WannaBeatsAppState();
}

class _WannaBeatsAppState extends ConsumerState<WannaBeatsApp> {
  late final AppLifecycleManager _lifecycleManager;

  @override
  void initState() {
    super.initState();
    _lifecycleManager = ref.read(appLifecycleManagerProvider);
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    _log.i('[WannaBeatsApp] Initializing app bootstrap...');

    await initializeAudioSession(ref);

    // Start app lifecycle monitoring
    _lifecycleManager.register();

    // Trigger auth bootstrap check
    final bootstrapService = ref.read(authBootstrapProvider.notifier);
    final isAuthenticated = await bootstrapService.checkAndRestoreAuth();

    _log.i('[WannaBeatsApp] Bootstrap complete: authenticated=$isAuthenticated');
  }

  @override
  void dispose() {
    _lifecycleManager.unregister();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch router to rebuild when auth state changes
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'WannaBeats',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
      ),
      routerConfig: router,
    );
  }
}
