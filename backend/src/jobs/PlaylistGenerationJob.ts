/**
 * Playlist Generation Job - Pre-generates playlists for popular stations
 * Scheduled: Every 24 hours at 3:00 AM UTC
 */

import type { Job } from 'bullmq';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import { RecommendationEngine } from '../services/RecommendationEngine';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';

export interface PlaylistGenerationJobData {
  jobId: string;
  timestamp: Date;
  limit?: number;
  topStationsOnly?: boolean;
}

export async function playlistGenerationJobProcessor(job: Job<PlaylistGenerationJobData>): Promise<{
  processedStations: number;
  playlistsGenerated: number;
  errors: number;
  completionTime: Date;
}> {
  try {
    const { limit = 50, topStationsOnly = true } = job.data;

    const prisma = Container.get('PrismaClient');
    const recommendationEngine = Container.get(RecommendationEngine);
    const analytics = Container.get('AnalyticsPort');

    console.warn(`🎵 Starting playlist generation job (ID: ${job.id})`);

    // Get popular stations (by follower count)
    const stations = await prisma.station.findMany({
      where: topStationsOnly
        ? {
            followers: {
              some: {}, // Has at least one follower
            },
          }
        : undefined,
      take: 50, // Process top 50 stations
      orderBy: {
        followers: {
          _count: 'desc',
        },
      },
      include: {
        followers: {
          select: { userId: true },
        },
      },
    });

    console.warn(`📊 Processing ${stations.length} stations`);

    let successCount = 0;
    let errorCount = 0;

    // Generate playlist for each station for its top followers
    for (const station of stations) {
      try {
        // Get top 5 followers of this station
        const topFollowers = station.followers.slice(0, 5);

        // Parallelize playlist generation for all followers of this station
        const playlistPromises = topFollowers.map(async (follower) => {
          try {
            const playlist = await recommendationEngine.generatePlaylist(
              follower.userId,
              station.id,
              limit
            );

            // Cache playlist with 24-hour TTL
            const cache = Container.get('CachePort');
            await cache.set(
              `playlist:${follower.userId}:${station.id}`,
              JSON.stringify(playlist),
              24 * 60 * 60
            );

            return { success: true };
          } catch (error) {
            console.error(
              `Error generating playlist for user ${follower.userId} in station ${station.id}:`,
              error
            );
            return { success: false };
          }
        });

        const results = await Promise.all(playlistPromises);
        successCount += results.filter((r) => r.success).length;
        errorCount += results.filter((r) => !r.success).length;

        // Small delay between stations to avoid overwhelming Spotify API
        await new Promise((resolve) => {
          setTimeout(resolve, 100);
        });
      } catch (error) {
        console.error(`Error processing station ${station.id}:`, error);
        errorCount++;
      }
    }

    const summary = {
      processedStations: stations.length,
      playlistsGenerated: successCount,
      errors: errorCount,
      completionTime: new Date(),
    };

    console.warn(`✅ Playlist generation completed:`, summary);

    // Track in analytics
    await analytics.trackEvent({
      name: 'playlist_generation_job_completed',
      timestamp: new Date(),
      properties: summary,
    });

    return summary;
  } catch (error) {
    console.error('Playlist generation job failed:', error);
    throw error;
  }
}
