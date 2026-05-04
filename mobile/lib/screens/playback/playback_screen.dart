import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/playback.dart';
import '../../models/station.dart';
import '../../services/playback_service.dart';
import '../../services/auth_service.dart';
import '../../services/stations_service.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/error_banner.dart';

/// Playback screen with real-time host and track updates
class PlaybackScreen extends ConsumerStatefulWidget {
  final String stationId;

  const PlaybackScreen({
    super.key,
    required this.stationId,
  });

  @override
  ConsumerState<PlaybackScreen> createState() => _PlaybackScreenState();
}

class _PlaybackScreenState extends ConsumerState<PlaybackScreen> {
  @override
  void initState() {
    super.initState();
    _joinStation();
  }

  void _joinStation() {
    final authState = ref.read(authServiceProvider);
    authState.maybeWhen(
      authenticated: (_, userId, __, ___, ____, _____) {
        ref.read(playbackServiceProvider.notifier).joinStation(
              userId: userId,
              stationId: widget.stationId,
            );
      },
      orElse: () {},
    );
  }

  @override
  void dispose() {
    ref.read(playbackServiceProvider.notifier).leaveStation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playbackState = ref.watch(playbackServiceProvider);
    final currentTrackDurationMs = ref.watch(currentTrackDurationMsProvider);
    final playbackWarning = ref.watch(playbackWarningMessageProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ref.read(playbackServiceProvider.notifier).leaveStation();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Now Playing'),
        ),
        body: _buildBody(playbackState, currentTrackDurationMs, playbackWarning),
      ),
    );
  }

  Widget _buildBody(
    PlaybackState playbackState,
    int? currentTrackDurationMs,
    String? playbackWarning,
  ) {
    if (playbackState.maybeWhen(loading: () => true, orElse: () => false)) {
      return const Center(child: LoadingIndicator());
    }

    final errorMessage = playbackState.maybeWhen(error: (message) => message, orElse: () => null);
    if (errorMessage != null) {
      return Center(
        child: ErrorBanner(message: errorMessage),
      );
    }

    final connected = playbackState.maybeMap(
      connected: (c) => c,
      orElse: () => null,
    );
    if (connected != null) {
      return _buildPlaybackContent(
        connected.hostId,
        connected.trackId,
        connected.positionMs,
        currentTrackDurationMs,
        playbackWarning,
        connected.upcomingTrack,
        connected.commentaryUrl,
        connected.trackName,
        connected.trackArtists,
        connected.trackImageUrl,
      );
    }

    return const Center(child: Text('No playback data'));
  }

  Widget _buildPlaybackContent(
    String hostId,
    String trackId,
    int positionMs,
    int? durationMs,
    String? playbackWarning,
    Track? upcomingTrack,
    String? commentaryUrl,
    String? trackName,
    List<String>? trackArtists,
    String? trackImageUrl,
  ) {
    final safeDurationMs = (durationMs != null && durationMs > 0) ? durationMs : null;
    final progress = safeDurationMs == null
        ? null
        : (positionMs / safeDurationMs).clamp(0.0, 1.0);

    // Look up host info from previously-fetched station list
    final stations = ref.watch(stationsServiceProvider);
    Host? host;
    for (final s in stations) {
      if (s.id == widget.stationId) {
        for (final h in s.hosts) {
          if (h.id == hostId) {
            host = h;
            break;
          }
        }
        break;
      }
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (playbackWarning != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                border: Border.all(color: Colors.amber.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      playbackWarning,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),

          // Album artwork
          _AlbumArt(imageUrl: trackImageUrl),
          const SizedBox(height: 24),

          // Track name + artists
          Text(
            trackName ?? trackId,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (trackArtists != null && trackArtists.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              trackArtists.join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withAlpha(153),
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 20),

          // Progress bar + time
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(positionMs),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withAlpha(128),
                    ),
                  ),
                  Text(
                    safeDurationMs != null ? _formatDuration(safeDurationMs) : '--:--',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurface.withAlpha(128),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Commentary banner (takes priority over host card when active)
          if (commentaryUrl != null)
            _CommentaryBanner(hostName: host?.name ?? 'Your Host'),

          // Host section
          if (commentaryUrl == null)
            _HostCard(host: host, hostId: hostId),

          // Up Next
          if (upcomingTrack != null) ...[
            const SizedBox(height: 16),
            _UpNextCard(track: upcomingTrack),
          ],
        ],
      ),
    );
  }

  String _formatDuration(int milliseconds) {
    final totalSeconds = (milliseconds / 1000).floor();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Large album art widget with graceful fallback
class _AlbumArt extends StatelessWidget {
  final String? imageUrl;

  const _AlbumArt({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const size = 220.0;

    Widget content = imageUrl != null
        ? Image.network(
            imageUrl!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholder(colorScheme, size),
          )
        : _placeholder(colorScheme, size);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(width: size, height: size, child: content),
    );
  }

  Widget _placeholder(ColorScheme colorScheme, double size) {
    return Container(
      width: size,
      height: size,
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.music_note_rounded,
        size: size * 0.4,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Host info card
class _HostCard extends StatelessWidget {
  final Host? host;
  final String hostId;

  const _HostCard({this.host, required this.hostId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = host?.name ?? 'Your Host';
    final avatarLabel = displayName.length >= 2
        ? displayName.substring(0, 2).toUpperCase()
        : displayName.toUpperCase();

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: host?.imageUrl != null
                  ? NetworkImage(host!.imageUrl!) as ImageProvider
                  : null,
              child: host?.imageUrl == null
                  ? Text(avatarLabel, style: const TextStyle(fontWeight: FontWeight.bold))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (host?.personality != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      host!.personality,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withAlpha(153),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Commentary active banner
class _CommentaryBanner extends StatelessWidget {
  final String hostName;

  const _CommentaryBanner({required this.hostName});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.mic_rounded, color: colorScheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hostName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Commentary playing...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer.withAlpha(200),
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

/// Up next track card
class _UpNextCard extends StatelessWidget {
  final Track track;

  const _UpNextCard({required this.track});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 48,
                height: 48,
                child: track.imageUrl != null
                    ? Image.network(
                        track.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: colorScheme.surfaceContainerHighest),
                      )
                    : Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.music_note, color: colorScheme.onSurfaceVariant),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Up next',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (track.artists.isNotEmpty)
                    Text(
                      track.artists.join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withAlpha(153),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

