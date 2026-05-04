import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_bootstrap_service.dart';

/// Smart splash screen that shows only if bootstrap check takes >500ms
class SmartSplashScreen extends ConsumerWidget {
  final Duration _debounceThreshold = const Duration(milliseconds: 500);

  const SmartSplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrapState = ref.watch(authBootstrapProvider);
    final theme = Theme.of(context);

    // If bootstrap is done, this widget shouldn't be visible - router will redirect
    // But if still checking, show splash only after 500ms
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo or app icon
            SizedBox(
              width: 80,
              height: 80,
              child: Image.asset(
                'assets/icons/app_icon.png',
                errorBuilder: (_, __, ___) => const Icon(Icons.radio, size: 56),
              ),
            ),
            const SizedBox(height: 24),
            // App name
            const Text(
              'wannabeats',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 48),
            // Loading indicator with fade-in if still checking after threshold
            FutureBuilder<void>(
              future: Future.delayed(_debounceThreshold),
              builder: (context, snapshot) {
                return AnimatedOpacity(
                  opacity: snapshot.connectionState == ConnectionState.done ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
