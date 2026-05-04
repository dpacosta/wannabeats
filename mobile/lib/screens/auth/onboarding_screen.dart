import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/stations_service.dart';

abstract class OnboardingStationInitializer {
  Future<void> initialize();
}

class DefaultOnboardingStationInitializer implements OnboardingStationInitializer {
  final Ref ref;

  DefaultOnboardingStationInitializer(this.ref);

  @override
  Future<void> initialize() async {
    final stationsNotifier = ref.read(stationsServiceProvider.notifier);
    await stationsNotifier.fetchStations();

    final currentStations = ref.read(stationsServiceProvider);
    if (currentStations.isEmpty) {
      await stationsNotifier.generateStarterStations(
        count: 3,
        idempotencyKey: 'onboarding-${DateTime.now().millisecondsSinceEpoch}',
      );
      await stationsNotifier.fetchStations();
    }
  }
}

final onboardingStationInitializerProvider = Provider<OnboardingStationInitializer>((ref) {
  return DefaultOnboardingStationInitializer(ref);
});

/// First-run onboarding that creates or loads starter stations after auth.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeStations();
  }

  Future<void> _initializeStations() async {
    try {
      await ref.read(onboardingStationInitializerProvider).initialize();

      final stations = ref.read(stationsServiceProvider);
      final destination = stations.isNotEmpty
          ? '/stations/${stations.first.id}'
          : '/stations';

      if (!mounted) return;
      context.go(destination);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Could not generate starter stations right now.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Setting Up Your Stations')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome, size: 72),
              const SizedBox(height: 24),
              Text(
                'Personalizing your radio',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                _error ?? 'Creating starter stations from your Spotify taste profile...',
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _error = null;
                        });
                        _initializeStations();
                      },
                      child: const Text('Retry'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.go('/stations'),
                      child: const Text('Skip for now'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
