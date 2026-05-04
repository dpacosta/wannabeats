import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/stations_service.dart';

/// Station detail screen
class StationDetailScreen extends ConsumerStatefulWidget {
  final String stationId;

  const StationDetailScreen({
    super.key,
    required this.stationId,
  });

  @override
  ConsumerState<StationDetailScreen> createState() =>
      _StationDetailScreenState();
}

class _StationDetailScreenState
    extends ConsumerState<StationDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(stationsServiceProvider);
    final matched = stations.where((s) => s.id == widget.stationId);
    final station = matched.isNotEmpty ? matched.first : null;

    if (station == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Station')),
        body: const Center(child: Text('Station not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(station.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Station info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(station.description),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(label: Text('${station.genre} - Music')),
                        Chip(label: Text('Vibe: ${station.vibe}')),
                        Chip(label: Text('Mood: ${station.mood}')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Hosts section
            Text(
              'Hosts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: station.hosts.length,
              itemBuilder: (context, index) {
                final host = station.hosts[index];
                return Card(
                  child: ListTile(
                    title: Text(host.name),
                    subtitle: Text(host.personality),
                    leading: host.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              host.imageUrl!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Play button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go(
                    '/stations/${station.id}/playback',
                  );
                },
                icon: const Icon(Icons.play_circle),
                label: const Text('Play Station'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
