import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/socket_connection.dart';
import '../services/socket_connection_manager.dart';

/// Visual indicator showing socket connection status
/// Displays connection status, reconnection attempts, and helpful messages
class ConnectionStatusIndicator extends ConsumerWidget {
  final bool showStatusText;
  final EdgeInsets padding;

  const ConnectionStatusIndicator({
    Key? key,
    this.showStatusText = true,
    this.padding = const EdgeInsets.all(8.0),
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(socketConnectionManagerProvider);
    final status = ref.watch(socketStatusProvider);

    return state.when(
      connected: () => const SizedBox.shrink(), // Hide when connected
      disconnected: (reason) => _buildStatusBanner(
        context,
        icon: Icons.cloud_off,
        label: 'Disconnected',
        color: Colors.grey,
        showText: showStatusText,
      ),
      connecting: () => _buildStatusBanner(
        context,
        icon: Icons.cloud_queue,
        label: 'Connecting...',
        color: Colors.blue,
        showText: showStatusText,
        isLoading: true,
      ),
      reconnecting: (attempt, nextRetryIn) => _buildStatusBanner(
        context,
        icon: Icons.cloud_upload,
        label: 'Reconnecting (attempt $attempt)...',
        color: Colors.orange,
        subtitle: 'Retry in ${nextRetryIn.inSeconds}s',
        showText: showStatusText,
        isLoading: true,
      ),
      error: (message) => _buildStatusBanner(
        context,
        icon: Icons.cloud_off,
        label: 'Connection Error',
        color: Colors.red,
        subtitle: message,
        showText: showStatusText,
      ),
    );
  }

  Widget _buildStatusBanner(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    String? subtitle,
    required bool showText,
    bool isLoading = false,
  }) {
    if (!showText) {
      return Padding(
        padding: padding,
        child: Tooltip(
          message: '$label${subtitle != null ? '\n$subtitle' : ''}',
          child: SizedBox(
            width: 24,
            height: 24,
            child: Stack(
              children: [
                Icon(icon, color: color, size: 24),
                if (isLoading)
                  Positioned.fill(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: color.withOpacity(0.1),
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Stack(
              children: [
                Icon(icon, color: color, size: 24),
                if (isLoading)
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      strokeWidth: 2,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color.withOpacity(0.8),
                          fontSize: 12,
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Connection status badge - compact version for app bar
class ConnectionStatusBadge extends ConsumerWidget {
  const ConnectionStatusBadge({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(socketConnectionManagerProvider);

    return state.when(
      connected: () => const Tooltip(
        message: 'Connected',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.cloud_done, color: Colors.green, size: 20),
        ),
      ),
      disconnected: (_) => const Tooltip(
        message: 'Disconnected',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.cloud_off, color: Colors.grey, size: 20),
        ),
      ),
      connecting: () => SizedBox(
        width: 24,
        height: 24,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
        ),
      ),
      reconnecting: (_, __) => SizedBox(
        width: 24,
        height: 24,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
          ),
        ),
      ),
      error: (_) => const Tooltip(
        message: 'Connection Error',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.error, color: Colors.red, size: 20),
        ),
      ),
    );
  }
}
