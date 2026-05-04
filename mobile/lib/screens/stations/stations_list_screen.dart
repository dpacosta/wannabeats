import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/station.dart';
import '../../services/stations_service.dart';
import '../../services/auth_service.dart';
import '../../services/socket_connection_manager.dart';

/// Stations list screen
class StationsListScreen extends ConsumerStatefulWidget {
  const StationsListScreen({super.key});

  @override
  ConsumerState<StationsListScreen> createState() =>
      _StationsListScreenState();
}

class _StationsListScreenState extends ConsumerState<StationsListScreen> {
  @override
  void initState() {
    super.initState();
    _loadStations();
    _ensureSocketConnected();
  }

  void _loadStations() {
    ref.read(stationsServiceProvider.notifier).fetchStations();
  }

  void _ensureSocketConnected() {
    final authState = ref.read(authServiceProvider);
    authState.maybeWhen(
      authenticated: (_, userId, __, ___, ____, _____) {
        ref
            .read(socketConnectionManagerProvider.notifier)
            .connect(userId: userId)
            .catchError((_) {});
      },
      orElse: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(stationsServiceProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await ref.read(authServiceProvider.notifier).logout();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Stations'),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                ref.read(authServiceProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ],
        ),
        body: stations.isEmpty
            ? _EmptyStationsView(
                onCreateTap: () => context.push('/stations/create'),
              )
            : RefreshIndicator(
                onRefresh: () async => _loadStations(),
                child: ListView.builder(
                  itemCount: stations.length,
                  itemBuilder: (context, index) {
                    final station = stations[index];
                    return _StationTile(
                      station: station,
                      onTap: () {
                        context.go('/stations/${station.id}');
                      },
                    );
                  },
                ),
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/stations/create'),
          tooltip: 'Create station',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

/// Station list tile widget
class _StationTile extends StatelessWidget {
  final Station station;
  final VoidCallback onTap;

  const _StationTile({
    required this.station,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(station.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              station.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(station.genre),
                  labelStyle: const TextStyle(fontSize: 10),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('${station.hosts.length} hosts'),
                  labelStyle: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        onTap: onTap,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// Empty state shown when the user has no stations yet
class _EmptyStationsView extends StatelessWidget {
  final VoidCallback onCreateTap;

  const _EmptyStationsView({
    required this.onCreateTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.radio_outlined,
              size: 72,
              color: colorScheme.primary.withAlpha(120),
            ),
            const SizedBox(height: 20),
            Text(
              'No stations yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first station and start\nlistening with your AI-powered host.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withAlpha(153),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onCreateTap,
              icon: const Icon(Icons.add),
              label: const Text('Create Station'),
            ),
          ],
        ),
      ),
    );
  }
}
