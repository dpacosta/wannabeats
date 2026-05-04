/**
 * Commentary Pre-generation Job - Pre-generates host commentary for upcoming transitions
 * Scheduled: Every 6 hours
 */

import type { Job } from 'bullmq';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import { LLMService } from '../services/LLMService';
import { VoiceService } from '../services/VoiceService';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';

export interface CommentaryPregenerationJobData {
  jobId: string;
  timestamp: Date;
  topStationsPercentile?: number; // Default 20 (top 20%)
}

export async function commentaryPregenerationJobProcessor(
  job: Job<CommentaryPregenerationJobData>
): Promise<{
  stationsProcessed: number;
  commentariesGenerated: number;
  voicesGenerated: number;
  errors: number;
  completionTime: Date;
}> {
  try {
    const { topStationsPercentile = 20 } = job.data;

    const prisma = Container.get('PrismaClient');
    const llmService = Container.get(LLMService);
    const voiceService = Container.get(VoiceService);
    const analytics = Container.get('AnalyticsPort');

    console.warn(`🎤 Starting commentary pre-generation job (ID: ${job.id})`);

    // Get total station count
    const totalStations = await prisma.station.count();
    const topStationCount = Math.ceil(totalStations * (topStationsPercentile / 100));

    // Get top stations by follower count
    const stations = await prisma.station.findMany({
      take: topStationCount,
      orderBy: {
        followers: {
          _count: 'desc',
        },
      },
      include: {
        hosts: true,
      },
    });

    console.warn(
      `📊 Pre-generating commentary for ${stations.length} top stations (${topStationsPercentile}th percentile)`
    );

    let commentariesGenerated = 0;
    let voicesGenerated = 0;
    let errors = 0;

    // Generate commentary for each station + host combination
    for (const station of stations) {
      try {
        const playlist = await prisma.generatedPlaylist.findFirst({
          where: {
            stationId: station.id,
            expiresAt: {
              gt: new Date(),
            },
          },
          orderBy: { createdAt: 'desc' },
          select: { tracks: true },
        });

        const spotifyTrackIds = playlist?.tracks || [];
        if (spotifyTrackIds.length < 2) {
          continue;
        }

        const stationHostIds = station.hosts.map((h) => h.hostId);
        if (stationHostIds.length === 0) {
          continue;
        }

        const maxPairs = Math.min(spotifyTrackIds.length - 1, 3);

        for (let i = 0; i < maxPairs; i++) {
          const fromSpotifyId = spotifyTrackIds[i];
          const toSpotifyId = spotifyTrackIds[i + 1];

          const [fromTrack, toTrack] = await Promise.all([
            prisma.track.findUnique({
              where: { spotifyId: fromSpotifyId },
              select: { id: true },
            }),
            prisma.track.findUnique({
              where: { spotifyId: toSpotifyId },
              select: { id: true },
            }),
          ]);

          if (!fromTrack || !toTrack) {
            continue;
          }

          for (const hostId of stationHostIds) {
            try {
              const dialogue = await llmService.generateDialogue({
                fromTrackId: fromTrack.id,
                toTrackId: toTrack.id,
                stationId: station.id,
                hostIds: [hostId],
                userId: 'system',
              });

              commentariesGenerated++;

              // Synthesize host commentary in background
              try {
                await voiceService.synthesizeCommentary({
                  text: dialogue.scriptText,
                  hostId,
                });
                voicesGenerated++;
              } catch (voiceError) {
                console.warn(`Voice synthesis failed for host ${hostId}:`, voiceError);
                // Don't fail the whole job if voice synthesis fails
              }
            } catch (_dialogueError) {
              console.error(`Error generating dialogue for station ${station.id}:`, _dialogueError);
              errors++;
            }
          }
        }

        // Staggered delay to avoid overwhelming LLM/Voice APIs
        await new Promise((resolve) => setTimeout(resolve, 50));
      } catch (_stationError) {
        console.error(`Error processing station ${station.id}:`, _stationError);
        errors++;
      }
    }

    const summary = {
      stationsProcessed: stations.length,
      commentariesGenerated,
      voicesGenerated,
      errors,
      completionTime: new Date(),
    };

    console.warn(`✅ Commentary pre-generation completed:`, summary);

    // Track in analytics
    await analytics.trackEvent({
      name: 'commentary_pregen_job_completed',
      timestamp: new Date(),
      properties: summary as Record<string, any>,
    });

    return summary;
  } catch (error) {
    console.error('Commentary pre-generation job failed:', error);
    throw error;
  }
}
