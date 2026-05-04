import 'package:flutter/material.dart';
import '../models/station.dart';

/// Reusable host card widget
class HostCard extends StatelessWidget {
  final Host host;
  final VoidCallback? onTap;

  const HostCard({
    super.key,
    required this.host,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (host.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    host.imageUrl!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                )
              else
                CircleAvatar(
                  radius: 60,
                  child: Text(host.name.substring(0, 1).toUpperCase()),
                ),
              const SizedBox(height: 12),
              Text(
                host.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                host.personality,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
