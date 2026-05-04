import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/station.dart';
import '../../services/api_client.dart';
import '../../services/stations_service.dart';

/// Fetches available hosts and caches them for selection in the create-station form.
final _availableHostsProvider = FutureProvider<List<Host>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/v1/hosts?limit=50');
  if (response.statusCode != 200) {
    throw Exception('Failed to load hosts: ${response.statusCode}');
  }
  final data = jsonDecode(response.body) as Map<String, dynamic>;
  return (data['data'] as List)
      .map((h) => Host.fromJson(h as Map<String, dynamic>))
      .toList();
});

/// Screen for creating a new station.
class CreateStationScreen extends ConsumerStatefulWidget {
  const CreateStationScreen({super.key});

  @override
  ConsumerState<CreateStationScreen> createState() => _CreateStationScreenState();
}

class _CreateStationScreenState extends ConsumerState<CreateStationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _genreController = TextEditingController();
  final _vibeController = TextEditingController();
  final _moodController = TextEditingController();

  final Set<String> _selectedHostIds = {};
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _genreController.dispose();
    _vibeController.dispose();
    _moodController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      await ref.read(stationsServiceProvider.notifier).createStation(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        genre: _genreController.text.trim(),
        vibe: _vibeController.text.trim(),
        mood: _moodController.text.trim(),
        hostIds: _selectedHostIds.toList(),
      );

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      setState(() {
        _submitError = 'Failed to create station. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hostsAsync = ref.watch(_availableHostsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Station'),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_submitError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _submitError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),

            // Station details
            _SectionHeader(title: 'Station Details'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                hintText: 'e.g. Late Night Vibes',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description *',
                hintText: 'What makes this station special?',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Description is required' : null,
            ),
            const SizedBox(height: 24),

            // Music style
            _SectionHeader(title: 'Music Style'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _genreController,
              decoration: const InputDecoration(
                labelText: 'Genre *',
                hintText: 'e.g. Hip-hop, Jazz, Electronic',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Genre is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vibeController,
              decoration: const InputDecoration(
                labelText: 'Vibe *',
                hintText: 'e.g. Chill, Energetic, Intimate',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Vibe is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _moodController,
              decoration: const InputDecoration(
                labelText: 'Mood *',
                hintText: 'e.g. Happy, Nostalgic, Focused',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Mood is required' : null,
            ),
            const SizedBox(height: 24),

            // Host selection
            _SectionHeader(title: 'Choose Hosts'),
            const SizedBox(height: 4),
            Text(
              'Select one or more AI hosts for this station.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(153),
              ),
            ),
            const SizedBox(height: 12),
            hostsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Could not load hosts. You can still create the station.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
              data: (hosts) => hosts.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No hosts available.',
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  : Column(
                      children: hosts
                          .map((host) => _HostCheckTile(
                                host: host,
                                selected: _selectedHostIds.contains(host.id),
                                onToggle: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedHostIds.add(host.id);
                                    } else {
                                      _selectedHostIds.remove(host.id);
                                    }
                                  });
                                },
                              ))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _HostCheckTile extends StatelessWidget {
  final Host host;
  final bool selected;
  final ValueChanged<bool> onToggle;

  const _HostCheckTile({
    required this.host,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final initial = host.name.length >= 2
        ? host.name.substring(0, 2).toUpperCase()
        : host.name.toUpperCase();

    return Card(
      elevation: 0,
      color: selected ? colorScheme.primaryContainer : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: selected
            ? BorderSide(color: colorScheme.primary, width: 1.5)
            : BorderSide.none,
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onToggle(!selected),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: host.imageUrl != null
                    ? NetworkImage(host.imageUrl!) as ImageProvider
                    : null,
                child: host.imageUrl == null
                    ? Text(initial,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      host.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? colorScheme.onPrimaryContainer : null,
                      ),
                    ),
                    Text(
                      host.personality,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? colorScheme.onPrimaryContainer.withAlpha(180)
                            : colorScheme.onSurface.withAlpha(153),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: selected,
                onChanged: (v) => onToggle(v ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
