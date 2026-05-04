/**
 * Cache Warmup Job - Refreshes cache for frequently accessed data
 * Scheduled: Every 12 hours
 */

import type { Job } from 'bullmq';
import { Container } from 'typedi';
import { PrismaClient } from '@prisma/client';
import type { CachePort } from '../domain/ports/CachePort';
import type { AnalyticsPort } from '../domain/ports/AnalyticsPort';

export interface CacheWarmupJobData {
  jobId: string;
  timestamp: Date;
  includeUserPreferences?: boolean;
  includeStationFollowers?: boolean;
}

export async function cacheWarmupJobProcessor(job: Job<CacheWarmupJobData>): Promise<{
  itemsWarmed: number;
  errors: number;
  completionTime: Date;
}> {
  try {
    const { includeUserPreferences = true, includeStationFollowers = true } = job.data;

    const prisma = Container.get('PrismaClient');
    const cache = Container.get('CachePort');
    const analytics = Container.get('AnalyticsPort');

    console.warn(`🔥 Starting cache warmup job (ID: ${job.id})`);

    let itemsWarmed = 0;
    let errors = 0;

    // Warm up user preferences cache
    if (includeUserPreferences) {
      try {
        console.warn('📌 Warming up user preferences...');

        const preferences = await prisma.userPreference.findMany({
          take: 10000, // Limit to prevent overwhelming memory
        });

        for (const pref of preferences) {
          try {
            const key = `user:preferences:${pref.userId}`;
            await cache.set(key, JSON.stringify(pref), 24 * 60 * 60); // 24-hour TTL

            itemsWarmed++;
          } catch (_cacheError) {
            console.error(`Error caching preferences for user ${pref.userId}:`, _cacheError);
            errors++;
          }
        }

        console.warn(`✅ Warmed up ${itemsWarmed} user preference caches`);
      } catch (_userPrefError) {
        console.error('Error warming up user preferences:', _userPrefError);
        errors++;
      }
    }

    // Warm up station follower counts
    if (includeStationFollowers) {
      try {
        console.warn('📌 Warming up station follower counts...');

        const stations = await prisma.station.findMany({
          include: {
            followers: {
              select: { userId: true },
            },
          },
          take: 5000,
        });

        for (const station of stations) {
          try {
            const key = `station:followers:${station.id}`;
            await cache.set(key, JSON.stringify(station.followers), 7 * 24 * 60 * 60); // 7-day TTL

            itemsWarmed++;
          } catch (_followerCacheError) {
            console.error(
              `Error caching followers for station ${station.id}:`,
              _followerCacheError
            );
            errors++;
          }
        }

        console.warn(`✅ Warmed up ${itemsWarmed} station follower caches`);
      } catch (_stationFollowerError) {
        console.error('Error warming up station followers:', _stationFollowerError);
        errors++;
      }
    }

    // Warm up host schedules
    try {
      console.warn('📌 Warming up host schedules...');

      const schedules = await prisma.hostSchedule.findMany({
        take: 10000,
      });

      for (const schedule of schedules) {
        try {
          const key = `host:schedule:${schedule.stationHostId}`;
          await cache.set(key, JSON.stringify(schedule), 24 * 60 * 60); // 24-hour TTL

          itemsWarmed++;
        } catch (_scheduleCacheError) {
          console.error(
            `Error caching schedule for stationHost ${schedule.stationHostId}:`,
            _scheduleCacheError
          );
          errors++;
        }
      }

      console.warn(`✅ Warmed up ${itemsWarmed} host schedule caches`);
    } catch (_hostScheduleError) {
      console.error('Error warming up host schedules:', _hostScheduleError);
      errors++;
    }

    const summary = {
      itemsWarmed,
      errors,
      completionTime: new Date(),
    };

    console.warn(`✅ Cache warmup completed:`, summary);

    // Track in analytics
    await analytics.trackEvent({
      name: 'cache_warmup_job_completed',
      timestamp: new Date(),
      properties: summary,
    });

    return summary;
  } catch (error) {
    console.error('Cache warmup job failed:', error);
    throw error;
  }
}
