import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/stations_service.dart';

abstract class PostLoginRouteDecider {
  Future<String> resolveRoute();
}

class DefaultPostLoginRouteDecider implements PostLoginRouteDecider {
  final Ref ref;

  DefaultPostLoginRouteDecider(this.ref);

  @override
  Future<String> resolveRoute() async {
    final notifier = ref.read(stationsServiceProvider.notifier);
    await notifier.fetchStations();

    final stations = ref.read(stationsServiceProvider);
    return stations.isEmpty ? '/onboarding' : '/stations';
  }
}

final postLoginRouteDeciderProvider = Provider<PostLoginRouteDecider>((ref) {
  return DefaultPostLoginRouteDecider(ref);
});

/// Lightweight post-login gate that decides onboarding vs stations.
class PostLoginGateScreen extends ConsumerStatefulWidget {
  const PostLoginGateScreen({super.key});

  @override
  ConsumerState<PostLoginGateScreen> createState() => _PostLoginGateScreenState();
}

class _PostLoginGateScreenState extends ConsumerState<PostLoginGateScreen> {
  @override
  void initState() {
    super.initState();
    _routeUser();
  }

  Future<void> _routeUser() async {
    try {
      final targetRoute = await ref.read(postLoginRouteDeciderProvider).resolveRoute();

      if (!mounted) return;
      context.go(targetRoute);
    } catch (_) {
      if (!mounted) return;
      // On network failure, prefer onboarding path which includes retry/skip UX.
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
