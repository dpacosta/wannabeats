import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_bootstrap_service.dart';
import 'splash_screen.dart';

/// Route guard that enforces authentication and handles bootstrap state
class AuthGuard extends ConsumerWidget {
  final Widget child;
  final bool requireAuth;

  const AuthGuard({
    Key? key,
    required this.child,
    this.requireAuth = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrapState = ref.watch(authBootstrapProvider);
    final isAuthenticated = ref.watch(authBootstrapAuthenticatedProvider);

    // Still checking auth status - show smart splash
    if (bootstrapState == AuthBootstrapState.checking) {
      return const SmartSplashScreen();
    }

    // If this route requires auth and user is not authenticated, return container
    // (Router will handle redirection based on auth state)
    if (requireAuth && !isAuthenticated) {
      return Container(
        color: Colors.transparent,
        child: const SizedBox.expand(),
      );
    }

    // If this route doesn't require auth (like login), show it always
    // or only if not authenticated
    if (!requireAuth && isAuthenticated) {
      return Container(
        color: Colors.transparent,
        child: const SizedBox.expand(),
      );
    }

    // Auth state matches requirement, show child
    return child;
  }
}

/// Extension for easier route guard wrapping
extension AuthGuardExtension on Widget {
  Widget guard({bool requireAuth = true}) {
    return AuthGuard(
      requireAuth: requireAuth,
      child: this,
    );
  }
}
