import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../widgets/error_banner.dart';

/// Login screen with Spotify OAuth button
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authServiceProvider);

    ref.listen(authServiceProvider, (previous, next) {
      next.maybeWhen(
        authenticated: (_, __, ___, ____, _____, ______) => context.go('/post-login'),
        orElse: () {},
      );
    });

    final isLoading = authState.maybeWhen(loading: () => true, orElse: () => false);
    final errorMessage = authState.maybeWhen(error: (message) => message, orElse: () => null);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WannaBeats'),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo/Title
              const Icon(
                Icons.radio,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'WannaBeats',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'AI-Powered Radio with Real-Time Commentary',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),

              // Login Button
              if (isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(authServiceProvider.notifier).loginWithSpotify();
                    },
                    icon: const Icon(Icons.music_note),
                    label: const Text('Login with Spotify'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF1DB954), // Spotify green
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

              // Error Banner
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: ErrorBanner(message: errorMessage),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
